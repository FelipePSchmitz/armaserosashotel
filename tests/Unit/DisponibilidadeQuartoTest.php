<?php

declare(strict_types=1);

namespace Tests\Unit;

use App\Domain\CalculadoraReserva;
use App\Repository\QuartoRepository;
use App\Repository\ReservaRepository;
use App\Service\ReservaService;
use App\Validator\ReservaValidator;
use DomainException;
use PDO;
use PDOException;
use PDOStatement;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

class DisponibilidadeQuartoTest extends TestCase
{
    private const CHECKIN_BASE = '2026-12-10';
    private const CHECKOUT_BASE = '2026-12-15';

    /**
     * @return array<string, array{0: list<array<string, mixed>>, 1: string, 2: string, 3: bool}>
     */
    public static function provedorCenariosDisponibilidade(): array
    {
        $reservaConfirmada = [
            'id_reserva' => 10,
            'checkin_previsto' => self::CHECKIN_BASE,
            'checkout_previsto' => self::CHECKOUT_BASE,
            'status' => 'confirmada',
        ];

        $reservaPendente = [
            'id_reserva' => 11,
            'checkin_previsto' => self::CHECKIN_BASE,
            'checkout_previsto' => self::CHECKOUT_BASE,
            'status' => 'pendente',
        ];

        return [
            'periodo totalmente livre sem reservas' => [[], '2026-12-10', '2026-12-15', true],
            'periodo livre posterior a reserva ativa' => [[$reservaConfirmada], '2026-12-20', '2026-12-23', true],
            'periodo livre anterior a reserva ativa' => [[$reservaConfirmada], '2026-12-01', '2026-12-05', true],
            'sobreposicao parcial no inicio' => [[$reservaConfirmada], '2026-12-08', '2026-12-12', false],
            'sobreposicao parcial no fim' => [[$reservaPendente], '2026-12-13', '2026-12-18', false],
            'sobreposicao total identica' => [[$reservaConfirmada], '2026-12-10', '2026-12-15', false],
            'sobreposicao total interna' => [[$reservaConfirmada], '2026-12-11', '2026-12-14', false],
            'sobreposicao total envolvente' => [[$reservaPendente], '2026-12-08', '2026-12-18', false],
            'adjacente checkin igual ao checkout existente' => [[$reservaConfirmada], '2026-12-15', '2026-12-18', true],
            'adjacente checkout igual ao checkin existente' => [[$reservaConfirmada], '2026-12-07', '2026-12-10', true],
            'reserva cancelada ignorada' => [[
                [
                    'id_reserva' => 12,
                    'checkin_previsto' => self::CHECKIN_BASE,
                    'checkout_previsto' => self::CHECKOUT_BASE,
                    'status' => 'cancelada',
                ],
            ], '2026-12-10', '2026-12-15', true],
            'reserva concluida ignorada' => [[
                [
                    'id_reserva' => 13,
                    'checkin_previsto' => self::CHECKIN_BASE,
                    'checkout_previsto' => self::CHECKOUT_BASE,
                    'status' => 'concluida',
                ],
            ], '2026-12-10', '2026-12-15', true],
        ];
    }

    /**
     * @param list<array<string, mixed>> $reservasRetornadas
     */
    #[DataProvider('provedorCenariosDisponibilidade')]
    public function testVerificaDisponibilidadeDoQuartoNoPeriodo(
        array $reservasRetornadas,
        string $checkin,
        string $checkout,
        bool $disponibilidadeEsperada
    ): void {
        $stmt = $this->createStub(PDOStatement::class);
        $stmt->method('execute')->willReturn(true);
        $stmt->method('fetchAll')->willReturn($reservasRetornadas);

        $pdo = $this->createStub(PDO::class);
        $pdo->method('prepare')->willReturn($stmt);

        $repositorio = new QuartoRepository($pdo);

        self::assertSame(
            $disponibilidadeEsperada,
            $repositorio->estaDisponivelNoPeriodo(1, $checkin, $checkout)
        );
    }

    public function testConsultaSqlDeConflitoEnviaPredicadosEParametrosEsperados(): void
    {
        $stmt = $this->createMock(PDOStatement::class);
        $stmt->expects(self::once())
            ->method('execute')
            ->with([
                ':id_quarto' => 4,
                ':checkout' => '2026-11-08',
                ':checkin' => '2026-11-05',
            ])
            ->willReturn(true);
        $stmt->expects(self::once())
            ->method('fetchAll')
            ->willReturn([]);

        $pdo = $this->createMock(PDO::class);
        $pdo->expects(self::once())
            ->method('prepare')
            ->with(self::callback(static function (string $sql): bool {
                return str_contains($sql, "status IN ('pendente', 'confirmada')")
                    && str_contains($sql, 'r.checkin_previsto < :checkout')
                    && str_contains($sql, 'r.checkout_previsto > :checkin');
            }))
            ->willReturn($stmt);

        $repositorio = new QuartoRepository($pdo);

        self::assertFalse($repositorio->possuiConflitoPeriodo(4, '2026-11-05', '2026-11-08'));
    }

    public function testBuscarPorIdRetornaDadosDoQuartoOuNull(): void
    {
        $dadosQuarto = [
            'id_quarto' => 1,
            'numero' => '101',
            'status' => 'disponivel',
            'tipo_quarto' => 'Standard',
            'preco_diaria' => '180.00',
            'capacidade' => 2,
        ];

        $stmtEncontrado = $this->createStub(PDOStatement::class);
        $stmtEncontrado->method('execute')->willReturn(true);
        $stmtEncontrado->method('fetch')->willReturn($dadosQuarto);

        $stmtInexistente = $this->createStub(PDOStatement::class);
        $stmtInexistente->method('execute')->willReturn(true);
        $stmtInexistente->method('fetch')->willReturn(false);

        $pdo = $this->createStub(PDO::class);
        $pdo->method('prepare')->willReturnOnConsecutiveCalls($stmtEncontrado, $stmtInexistente);

        $repositorio = new QuartoRepository($pdo);

        self::assertSame($dadosQuarto, $repositorio->buscarPorId(1));
        self::assertNull($repositorio->buscarPorId(999));
    }

    public function testServicoBloqueiaOverbookingQuandoPeriodoPossuiConflito(): void
    {
        $quartoRepository = $this->createStub(QuartoRepository::class);
        $quartoRepository->method('buscarPorId')->willReturn([
            'id_quarto' => 4,
            'numero' => '201',
            'status' => 'disponivel',
            'tipo_quarto' => 'Luxo',
            'preco_diaria' => 300.00,
            'capacidade' => 3,
        ]);
        $quartoRepository->method('estaDisponivelNoPeriodo')->willReturn(false);

        $reservaRepository = $this->createMock(ReservaRepository::class);
        $reservaRepository->expects(self::never())->method('criarReservaAtomica');

        $service = new ReservaService(
            new CalculadoraReserva(),
            new ReservaValidator($quartoRepository),
            $quartoRepository,
            $reservaRepository
        );

        $this->expectException(DomainException::class);
        $this->expectExceptionMessage('Quarto indisponível para o período selecionado.');

        $service->criarReserva([
            'id_hospede' => 1,
            'id_quarto' => 4,
            'checkin' => '2026-11-06',
            'checkout' => '2026-11-09',
            'quantidade_hospedes' => 2,
        ]);
    }

    public function testServicoCriaReservaAtomicaQuandoQuartoDisponivelERollbackEmFalha(): void
    {
        $quartoRepository = $this->createStub(QuartoRepository::class);
        $quartoRepository->method('buscarPorId')->willReturn([
            'id_quarto' => 1,
            'numero' => '101',
            'status' => 'disponivel',
            'tipo_quarto' => 'Standard',
            'preco_diaria' => 180.00,
            'capacidade' => 2,
        ]);
        $quartoRepository->method('estaDisponivelNoPeriodo')->willReturn(true);

        $stmtReserva = $this->createStub(PDOStatement::class);
        $stmtReserva->method('execute')->willReturn(true);
        $stmtReserva->method('fetchColumn')->willReturn(42);

        $stmtAuxiliar = $this->createStub(PDOStatement::class);
        $stmtAuxiliar->method('execute')->willReturn(true);

        $pdoSucesso = $this->createMock(PDO::class);
        $pdoSucesso->expects(self::once())->method('beginTransaction')->willReturn(true);
        $pdoSucesso->expects(self::exactly(3))
            ->method('prepare')
            ->willReturnOnConsecutiveCalls($stmtReserva, $stmtAuxiliar, $stmtAuxiliar);
        $pdoSucesso->expects(self::once())->method('commit')->willReturn(true);

        $service = new ReservaService(
            new CalculadoraReserva(),
            new ReservaValidator($quartoRepository),
            $quartoRepository,
            new ReservaRepository($pdoSucesso)
        );

        $idCriado = $service->criarReserva([
            'id_hospede' => 1,
            'id_quarto' => 1,
            'checkin' => '2026-12-20',
            'checkout' => '2026-12-23',
            'quantidade_hospedes' => 2,
        ]);

        self::assertSame(42, $idCriado);

        $stmtFalha = $this->createStub(PDOStatement::class);
        $stmtFalha->method('execute')->willThrowException(new PDOException('Violacao simulada'));

        $pdoFalha = $this->createMock(PDO::class);
        $pdoFalha->expects(self::once())->method('beginTransaction')->willReturn(true);
        $pdoFalha->expects(self::once())->method('prepare')->willReturn($stmtFalha);
        $pdoFalha->expects(self::once())->method('inTransaction')->willReturn(true);
        $pdoFalha->expects(self::once())->method('rollBack')->willReturn(true);

        $repositorioFalha = new ReservaRepository($pdoFalha);

        $this->expectException(PDOException::class);
        $repositorioFalha->criarReservaAtomica([
            'id_hospede' => 1,
            'id_quarto' => 1,
            'checkin_previsto' => '2026-12-20',
            'checkout_previsto' => '2026-12-23',
            'quantidade_hospedes' => 2,
            'valor_diaria' => 180.00,
            'quantidade_diarias' => 3,
            'valor_total' => 540.00,
        ]);
    }
}
