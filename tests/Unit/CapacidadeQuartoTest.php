<?php

declare(strict_types=1);

namespace Tests\Unit;

use App\Repository\QuartoRepository;
use App\Validator\ReservaValidator;
use DomainException;
use InvalidArgumentException;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

class CapacidadeQuartoTest extends TestCase
{
    /**
     * @return array<string, array{0: int, 1: int, 2: string}>
     */
    public static function provedorHospedesDentroENoLimite(): array
    {
        return [
            'um hospede em quarto standard capacidade 2' => [1, 2, 'Standard'],
            'limite exato em quarto standard capacidade 2' => [2, 2, 'Standard'],
            'dois hospedes em quarto luxo capacidade 3' => [2, 3, 'Luxo'],
            'limite exato em quarto luxo capacidade 3' => [3, 3, 'Luxo'],
            'tres hospedes em suite capacidade 4' => [3, 4, 'Suite'],
            'limite exato em suite capacidade 4' => [4, 4, 'Suite'],
        ];
    }

    #[DataProvider('provedorHospedesDentroENoLimite')]
    public function testAprovaQuantidadeDentroENoLimiteExatoDaCapacidade(
        int $quantidadeHospedes,
        int $capacidadeQuarto,
        string $tipoQuarto
    ): void {
        $quartoEsperado = [
            'id_quarto' => 1,
            'numero' => '101',
            'status' => 'disponivel',
            'tipo_quarto' => $tipoQuarto,
            'preco_diaria' => 200.00,
            'capacidade' => $capacidadeQuarto,
        ];

        $repositorio = $this->createStub(QuartoRepository::class);
        $repositorio->method('buscarPorId')->willReturn($quartoEsperado);

        $validador = new ReservaValidator($repositorio);
        $quartoValidado = $validador->validarQuartoDisponivelECapacidade(1, $quantidadeHospedes);

        self::assertSame($quartoEsperado, $quartoValidado);
    }

    /**
     * @return array<string, array{0: int, 1: int}>
     */
    public static function provedorCapacidadeExcedida(): array
    {
        return [
            'tres hospedes em quarto capacidade 2' => [3, 2],
            'quatro hospedes em quarto capacidade 3' => [4, 3],
            'cinco hospedes em suite capacidade 4' => [5, 4],
            'dez hospedes em quarto economico capacidade 2' => [10, 2],
        ];
    }

    #[DataProvider('provedorCapacidadeExcedida')]
    public function testBloqueiaQuantidadeAcimaDaCapacidadeMaxima(
        int $quantidadeHospedes,
        int $capacidadeQuarto
    ): void {
        $repositorio = $this->createStub(QuartoRepository::class);
        $repositorio->method('buscarPorId')->willReturn([
            'id_quarto' => 2,
            'numero' => '102',
            'status' => 'disponivel',
            'tipo_quarto' => 'Standard',
            'preco_diaria' => 180.00,
            'capacidade' => $capacidadeQuarto,
        ]);

        $validador = new ReservaValidator($repositorio);

        $this->expectException(DomainException::class);
        $this->expectExceptionMessage(
            sprintf('Capacidade excedida! Este quarto comporta no máximo %d hóspede(s).', $capacidadeQuarto)
        );

        $validador->validarQuartoDisponivelECapacidade(2, $quantidadeHospedes);
    }

    /**
     * @return array<string, array{0: mixed}>
     */
    public static function provedorQuantidadesInvalidas(): array
    {
        return [
            'zero inteiro' => [0],
            'zero string' => ['0'],
            'negativo inteiro' => [-1],
            'negativo string' => ['-3'],
            'string vazia' => [''],
            'texto nao numerico' => ['dois'],
            'decimal string' => ['2.5'],
            'decimal float' => [2.5],
            'nulo' => [null],
            'booleano verdadeiro' => [true],
            'array vazio' => [[]],
        ];
    }

    #[DataProvider('provedorQuantidadesInvalidas')]
    public function testRejeitaQuantidadeDeHospedesMenorOuIgualAZeroOuInvalida(mixed $quantidade): void
    {
        $repositorio = $this->createStub(QuartoRepository::class);
        $validador = new ReservaValidator($repositorio);

        $this->expectException(InvalidArgumentException::class);
        $this->expectExceptionMessage('Informe uma quantidade válida de hóspedes.');

        $validador->validarQuantidadeHospedes($quantidade);
    }

    /**
     * @return array<string, array{0: int, 1: string, 2: string}>
     */
    public static function provedorQuartosIndisponiveis(): array
    {
        return [
            'quarto 105 id 8 em manutencao' => [8, '105', 'manutencao'],
            'quarto desativado com status inativo' => [9, '106', 'inativo'],
        ];
    }

    #[DataProvider('provedorQuartosIndisponiveis')]
    public function testBloqueiaQuartoComStatusDiferenteDeDisponivel(
        int $idQuarto,
        string $numero,
        string $status
    ): void {
        $repositorio = $this->createMock(QuartoRepository::class);
        $repositorio->expects(self::once())
            ->method('buscarPorId')
            ->with($idQuarto)
            ->willReturn([
                'id_quarto' => $idQuarto,
                'numero' => $numero,
                'status' => $status,
                'tipo_quarto' => 'Standard',
                'preco_diaria' => 180.00,
                'capacidade' => 2,
            ]);

        $validador = new ReservaValidator($repositorio);

        $this->expectException(DomainException::class);
        $this->expectExceptionMessage('Este quarto não está disponível para reserva no momento.');

        $validador->validarQuartoDisponivelECapacidade($idQuarto, 1);
    }

    /**
     * @return array<string, array{0: array<string, mixed>, 1: string}>
     */
    public static function provedorEntradasComHospedeOuQuartoInvalido(): array
    {
        return [
            'hospede vazio' => [
                ['id_hospede' => '', 'id_quarto' => '1', 'quantidade_hospedes' => '2'],
                'Selecione um hóspede válido.',
            ],
            'hospede zero' => [
                ['id_hospede' => 0, 'id_quarto' => 1, 'quantidade_hospedes' => 2],
                'Selecione um hóspede válido.',
            ],
            'quarto negativo' => [
                ['id_hospede' => 1, 'id_quarto' => -5, 'quantidade_hospedes' => 2],
                'Quarto inválido. Selecione um quarto disponível.',
            ],
            'quarto nao numerico' => [
                ['id_hospede' => '3', 'id_quarto' => 'abc', 'quantidade_hospedes' => '1'],
                'Quarto inválido. Selecione um quarto disponível.',
            ],
        ];
    }

    /**
     * @param array<string, mixed> $dados
     */
    #[DataProvider('provedorEntradasComHospedeOuQuartoInvalido')]
    public function testRejeitaSelecaoInvalidaDeHospedeOuQuarto(array $dados, string $mensagemEsperada): void
    {
        $repositorio = $this->createStub(QuartoRepository::class);
        $validador = new ReservaValidator($repositorio);

        $this->expectException(InvalidArgumentException::class);
        $this->expectExceptionMessage($mensagemEsperada);

        $validador->validarDadosEntrada($dados);
    }

    public function testValidaDadosEntradaCorretosERejeitaQuartoInexistenteNoBanco(): void
    {
        $repositorio = $this->createMock(QuartoRepository::class);
        $repositorio->expects(self::once())
            ->method('buscarPorId')
            ->with(999)
            ->willReturn(null);

        $validador = new ReservaValidator($repositorio);

        $entrada = $validador->validarDadosEntrada([
            'id_hospede' => '5',
            'id_quarto' => '999',
            'quantidade_hospedes' => '2',
        ]);

        self::assertSame(
            ['id_hospede' => 5, 'id_quarto' => 999, 'quantidade_hospedes' => 2],
            $entrada
        );

        $this->expectException(DomainException::class);
        $this->expectExceptionMessage('Quarto inválido. Selecione um quarto disponível.');

        $validador->validarQuartoDisponivelECapacidade($entrada['id_quarto'], $entrada['quantidade_hospedes']);
    }
}
