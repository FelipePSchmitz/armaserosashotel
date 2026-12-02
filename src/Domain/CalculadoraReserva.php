<?php

declare(strict_types=1);

namespace App\Domain;

use DateTimeImmutable;
use DateTimeZone;
use InvalidArgumentException;

class CalculadoraReserva
{
    private const FORMATO_DATA = 'Y-m-d';

    public function converterData(string $data): DateTimeImmutable
    {
        $objetoData = DateTimeImmutable::createFromFormat(
            '!' . self::FORMATO_DATA,
            $data,
            new DateTimeZone('UTC')
        );

        if ($objetoData === false || $objetoData->format(self::FORMATO_DATA) !== $data) {
            throw new InvalidArgumentException('Informe datas válidas no formato AAAA-MM-DD.');
        }

        return $objetoData;
    }

    public function calcularDiarias(string $checkin, string $checkout): int
    {
        $dataCheckin = $this->converterData($checkin);
        $dataCheckout = $this->converterData($checkout);

        if ($dataCheckout <= $dataCheckin) {
            throw new InvalidArgumentException('A data do check-out deve ser posterior à data do check-in.');
        }

        return (int) $dataCheckin->diff($dataCheckout)->days;
    }

    public function calcularValorTotal(float $precoDiaria, int $diarias): float
    {
        if ($precoDiaria < 0) {
            throw new InvalidArgumentException('O valor da diária não pode ser negativo.');
        }

        if ($diarias < 1) {
            throw new InvalidArgumentException('A quantidade de diárias deve ser maior ou igual a 1.');
        }

        return round($precoDiaria * $diarias, 2);
    }
}
