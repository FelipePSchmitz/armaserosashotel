<?php

declare(strict_types=1);

namespace Tests\Unit;

use App\Domain\CalculadoraReserva;
use InvalidArgumentException;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

class CalculadoraReservaTest extends TestCase
{
    private CalculadoraReserva $calculadora;

    protected function setUp(): void
    {
        $this->calculadora = new CalculadoraReserva();
    }

    /**
     * @return array<string, array{0: string, 1: string, 2: int}>
     */
    public static function provedorDatasValidas(): array
    {
        return [
            'uma diaria simples' => ['2026-10-10', '2026-10-11', 1],
            'multiplas diarias no mesmo mes' => ['2026-10-10', '2026-10-15', 5],
            'virada de mes' => ['2026-01-29', '2026-02-02', 4],
            'fevereiro em ano bissexto' => ['2028-02-28', '2028-03-01', 2],
            'virada de ano' => ['2026-12-30', '2027-01-02', 3],
        ];
    }

    #[DataProvider('provedorDatasValidas')]
    public function testCalculaNumeroExatoDeDiarias(string $checkin, string $checkout, int $esperado): void
    {
        $diarias = $this->calculadora->calcularDiarias($checkin, $checkout);

        self::assertSame($esperado, $diarias);
    }

    /**
     * @return array<string, array{0: string, 1: string}>
     */
    public static function provedorOrdemCronologicaInvalida(): array
    {
        return [
            'datas iguais' => ['2026-11-10', '2026-11-10'],
            'checkout um dia anterior' => ['2026-11-10', '2026-11-09'],
            'checkout em mes anterior' => ['2026-11-10', '2026-10-10'],
            'checkout em ano anterior' => ['2026-01-05', '2025-12-31'],
        ];
    }

    #[DataProvider('provedorOrdemCronologicaInvalida')]
    public function testRejeitaDatasIguaisOuCheckoutAnteriorAoCheckin(string $checkin, string $checkout): void
    {
        $this->expectException(InvalidArgumentException::class);
        $this->expectExceptionMessage('A data do check-out deve ser posterior à data do check-in.');

        $this->calculadora->calcularDiarias($checkin, $checkout);
    }

    /**
     * @return array<string, array{0: string, 1: string}>
     */
    public static function provedorDatasMalformadasOuVazias(): array
    {
        return [
            'ambas vazias' => ['', ''],
            'checkin vazio' => ['', '2026-10-15'],
            'checkout vazio' => ['2026-10-10', ''],
            'formato brasileiro dd/mm/yyyy' => ['10/10/2026', '15/10/2026'],
            'sem zeros a esquerda' => ['2026-5-1', '2026-5-3'],
            'dia 29 de fevereiro em ano nao bissexto' => ['2026-02-29', '2026-03-02'],
            'dia 31 em mes de 30 dias' => ['2026-04-31', '2026-05-02'],
            'mes inexistente' => ['2026-13-01', '2026-13-05'],
            'data com horario anexado' => ['2026-10-10 14:00:00', '2026-10-12'],
            'texto arbitrario' => ['data-invalida', '2026-10-12'],
        ];
    }

    #[DataProvider('provedorDatasMalformadasOuVazias')]
    public function testRejeitaDatasVaziasOuMalformadas(string $checkin, string $checkout): void
    {
        $this->expectException(InvalidArgumentException::class);
        $this->expectExceptionMessage('Informe datas válidas no formato AAAA-MM-DD.');

        $this->calculadora->calcularDiarias($checkin, $checkout);
    }

    /**
     * @return array<string, array{0: float, 1: int, 2: float}>
     */
    public static function provedorValoresTotaisBrl(): array
    {
        return [
            'tarifa standard tres diarias' => [180.00, 3, 540.00],
            'tarifa suite quatro diarias' => [450.00, 4, 1800.00],
            'tarifa com centavos' => [199.90, 3, 599.70],
            'precisao ponto flutuante ieee754' => [149.99, 3, 449.97],
            'arredondamento para duas casas decimais' => [185.755, 3, 557.27],
            'tarifa promocional zerada' => [0.00, 2, 0.00],
        ];
    }

    #[DataProvider('provedorValoresTotaisBrl')]
    public function testCalculaValorTotalComPrecisaoDecimal(float $precoDiaria, int $diarias, float $esperado): void
    {
        $valorTotal = $this->calculadora->calcularValorTotal($precoDiaria, $diarias);

        self::assertSame($esperado, $valorTotal);
    }

    /**
     * @return array<string, array{0: float, 1: int}>
     */
    public static function provedorParametrosInvalidosValorTotal(): array
    {
        return [
            'preco diaria negativo' => [-150.00, 2],
            'zero diarias' => [180.00, 0],
            'diarias negativas' => [180.00, -2],
        ];
    }

    #[DataProvider('provedorParametrosInvalidosValorTotal')]
    public function testRejeitaPrecoNegativoOuDiariasInvalidas(float $precoDiaria, int $diarias): void
    {
        $this->expectException(InvalidArgumentException::class);

        $this->calculadora->calcularValorTotal($precoDiaria, $diarias);
    }
}
