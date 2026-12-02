<?php

declare(strict_types=1);

namespace Tests\Integration;

use App\Database\Conexao;
use App\Domain\CalculadoraReserva;
use App\Repository\QuartoRepository;
use App\Repository\ReservaRepository;
use App\Service\ReservaService;
use App\Validator\ReservaValidator;
use DomainException;
use PDO;
use PDOException;
use PHPUnit\Framework\TestCase;

class PersistenciaReservaTest extends TestCase
{
    private ?PDO $pdo = null;
    private ReservaRepository $reservaRepository;
    private ReservaService $reservaService;

    /** @var list<int> */
    private array $reservasCriadas = [];

    protected function setUp(): void
    {
        $emCi = getenv('CI') === 'true';

        if (!extension_loaded('pdo_pgsql')) {
            if ($emCi) {
                self::fail('A extensão pdo_pgsql deve estar habilitada obrigatoriamente no pipeline de CI.');
            }

            self::markTestSkipped('Extensão pdo_pgsql não disponível no ambiente local.');
        }

        Conexao::carregarEnv(dirname(__DIR__, 2) . '/.env');

        try {
            $this->pdo = Conexao::criar();
        } catch (PDOException $excecao) {
            if ($emCi) {
                self::fail('Falha de conexão com PostgreSQL no pipeline de CI: ' . $excecao->getMessage());
            }

            self::markTestSkipped('Instância PostgreSQL inacessível no ambiente local.');
        }

        $quartoRepository = new QuartoRepository($this->pdo);
        $this->reservaRepository = new ReservaRepository($this->pdo);
        $this->reservaService = new ReservaService(
            new CalculadoraReserva(),
            new ReservaValidator($quartoRepository),
            $quartoRepository,
            $this->reservaRepository
        );
    }

    protected function tearDown(): void
    {
        if ($this->pdo === null || $this->reservasCriadas === []) {
            return;
        }

        if ($this->pdo->inTransaction()) {
            $this->pdo->rollBack();
        }

        $delHistorico = $this->pdo->prepare('DELETE FROM historico_reserva WHERE id_reserva = :id_reserva');
        $delReservaQuarto = $this->pdo->prepare('DELETE FROM reserva_quarto WHERE id_reserva = :id_reserva');
        $delReserva = $this->pdo->prepare('DELETE FROM reserva WHERE id_reserva = :id_reserva');

        foreach ($this->reservasCriadas as $idReserva) {
            $delHistorico->execute([':id_reserva' => $idReserva]);
            $delReservaQuarto->execute([':id_reserva' => $idReserva]);
            $delReserva->execute([':id_reserva' => $idReserva]);
        }

        $this->reservasCriadas = [];
    }

    public function testCommitAtomicoGravaNasTresTabelasRelacionadas(): void
    {
        self::assertNotNull($this->pdo);

        $idReserva = $this->reservaService->criarReserva([
            'id_hospede' => 1,
            'id_quarto' => 1,
            'checkin' => '2028-06-10',
            'checkout' => '2028-06-13',
            'quantidade_hospedes' => 2,
        ]);
        $this->reservasCriadas[] = $idReserva;

        self::assertGreaterThan(0, $idReserva);
        self::assertFalse($this->pdo->inTransaction());

        $stmtReserva = $this->pdo->prepare('SELECT * FROM reserva WHERE id_reserva = :id_reserva');
        $stmtReserva->execute([':id_reserva' => $idReserva]);
        $reserva = $stmtReserva->fetch();

        self::assertIsArray($reserva);
        self::assertSame(1, (int) $reserva['id_hospede']);
        self::assertSame('2028-06-10', $reserva['checkin_previsto']);
        self::assertSame('2028-06-13', $reserva['checkout_previsto']);
        self::assertSame(2, (int) $reserva['quantidade_hospedes']);
        self::assertSame('pendente', $reserva['status']);
        self::assertEqualsWithDelta(540.00, (float) $reserva['valor_total'], 0.001);

        $stmtQuarto = $this->pdo->prepare('SELECT * FROM reserva_quarto WHERE id_reserva = :id_reserva');
        $stmtQuarto->execute([':id_reserva' => $idReserva]);
        $reservaQuarto = $stmtQuarto->fetch();

        self::assertIsArray($reservaQuarto);
        self::assertSame(1, (int) $reservaQuarto['id_quarto']);
        self::assertSame(3, (int) $reservaQuarto['quantidade_diarias']);
        self::assertEqualsWithDelta(180.00, (float) $reservaQuarto['valor_diaria'], 0.001);
        self::assertEqualsWithDelta(540.00, (float) $reservaQuarto['valor_total'], 0.001);

        $stmtHistorico = $this->pdo->prepare('SELECT * FROM historico_reserva WHERE id_reserva = :id_reserva');
        $stmtHistorico->execute([':id_reserva' => $idReserva]);
        $historico = $stmtHistorico->fetch();

        self::assertIsArray($historico);
        self::assertNull($historico['status_anterior']);
        self::assertSame('pendente', $historico['status_novo']);
        self::assertSame('Reserva criada', $historico['observacao']);
    }

    public function testRollbackCompletoSemRegistrosOrfaosEmViolacaoDeForeignKeyNaSegundaEtapa(): void
    {
        self::assertNotNull($this->pdo);

        $contagemAntes = $this->capturarContagens();

        try {
            $this->reservaRepository->criarReservaAtomica([
                'id_hospede' => 1,
                'id_quarto' => 999999,
                'checkin_previsto' => '2028-07-01',
                'checkout_previsto' => '2028-07-03',
                'quantidade_hospedes' => 2,
                'valor_diaria' => 180.00,
                'quantidade_diarias' => 2,
                'valor_total' => 360.00,
            ]);
            self::fail('Era esperada uma PDOException por violação de chave estrangeira fk_rq_quarto.');
        } catch (PDOException) {
            self::assertFalse($this->pdo->inTransaction());
        }

        self::assertSame($contagemAntes, $this->capturarContagens());
    }

    public function testRollbackCompletoEmViolacaoDaConstraintCkDatasReserva(): void
    {
        self::assertNotNull($this->pdo);

        $contagemAntes = $this->capturarContagens();

        try {
            $this->reservaRepository->criarReservaAtomica([
                'id_hospede' => 1,
                'id_quarto' => 1,
                'checkin_previsto' => '2028-07-15',
                'checkout_previsto' => '2028-07-10',
                'quantidade_hospedes' => 1,
                'valor_diaria' => 180.00,
                'quantidade_diarias' => 1,
                'valor_total' => 180.00,
            ]);
            self::fail('Era esperada uma PDOException por violação da constraint ck_datas_reserva.');
        } catch (PDOException) {
            self::assertFalse($this->pdo->inTransaction());
        }

        self::assertSame($contagemAntes, $this->capturarContagens());
    }

    public function testBloqueiaOverbookingIntegradoEPermiteCheckinNoDiaDoCheckoutAnterior(): void
    {
        $idPrimeira = $this->reservaService->criarReserva([
            'id_hospede' => 2,
            'id_quarto' => 2,
            'checkin' => '2028-08-10',
            'checkout' => '2028-08-14',
            'quantidade_hospedes' => 2,
        ]);
        $this->reservasCriadas[] = $idPrimeira;

        $contagemAposPrimeira = $this->capturarContagens();

        try {
            $this->reservaService->criarReserva([
                'id_hospede' => 3,
                'id_quarto' => 2,
                'checkin' => '2028-08-12',
                'checkout' => '2028-08-16',
                'quantidade_hospedes' => 1,
            ]);
            self::fail('Era esperado bloqueio de overbooking para o mesmo quarto e período sobreposto.');
        } catch (DomainException $excecao) {
            self::assertSame('Quarto indisponível para o período selecionado.', $excecao->getMessage());
        }

        self::assertSame($contagemAposPrimeira, $this->capturarContagens());

        $idAdjacente = $this->reservaService->criarReserva([
            'id_hospede' => 3,
            'id_quarto' => 2,
            'checkin' => '2028-08-14',
            'checkout' => '2028-08-16',
            'quantidade_hospedes' => 1,
        ]);
        $this->reservasCriadas[] = $idAdjacente;

        self::assertGreaterThan($idPrimeira, $idAdjacente);
    }

    public function testBloqueiaReservaIntegradaNoQuartoId8EmManutencao(): void
    {
        $contagemAntes = $this->capturarContagens();

        try {
            $this->reservaService->criarReserva([
                'id_hospede' => 1,
                'id_quarto' => 8,
                'checkin' => '2028-09-01',
                'checkout' => '2028-09-04',
                'quantidade_hospedes' => 1,
            ]);
            self::fail('Era esperado bloqueio de reserva para o Quarto ID 8 (manutencao).');
        } catch (DomainException $excecao) {
            self::assertSame('Este quarto não está disponível para reserva no momento.', $excecao->getMessage());
        }

        self::assertSame($contagemAntes, $this->capturarContagens());
    }

    /**
     * @return array{reserva: int, reserva_quarto: int, historico_reserva: int}
     */
    private function capturarContagens(): array
    {
        self::assertNotNull($this->pdo);

        return [
            'reserva' => (int) $this->pdo->query('SELECT COUNT(*) FROM reserva')->fetchColumn(),
            'reserva_quarto' => (int) $this->pdo->query('SELECT COUNT(*) FROM reserva_quarto')->fetchColumn(),
            'historico_reserva' => (int) $this->pdo->query('SELECT COUNT(*) FROM historico_reserva')->fetchColumn(),
        ];
    }
}
