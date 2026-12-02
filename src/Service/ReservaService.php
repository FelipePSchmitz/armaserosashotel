<?php

declare(strict_types=1);

namespace App\Service;

use App\Domain\CalculadoraReserva;
use App\Repository\QuartoRepository;
use App\Repository\ReservaRepository;
use App\Validator\ReservaValidator;
use DomainException;

class ReservaService
{
    public function __construct(
        private readonly CalculadoraReserva $calculadora,
        private readonly ReservaValidator $validador,
        private readonly QuartoRepository $quartoRepository,
        private readonly ReservaRepository $reservaRepository
    ) {
    }

    /**
     * @param array<string, mixed> $dados
     */
    public function criarReserva(array $dados): int
    {
        $checkin = (string) ($dados['checkin'] ?? '');
        $checkout = (string) ($dados['checkout'] ?? '');

        $diarias = $this->calculadora->calcularDiarias($checkin, $checkout);
        $entrada = $this->validador->validarDadosEntrada($dados);
        $idQuarto = $entrada['id_quarto'];
        $quantidadeHospedes = $entrada['quantidade_hospedes'];

        $quarto = $this->validador->validarQuartoDisponivelECapacidade($idQuarto, $quantidadeHospedes);

        if (!$this->quartoRepository->estaDisponivelNoPeriodo($idQuarto, $checkin, $checkout)) {
            throw new DomainException('Quarto indisponível para o período selecionado.');
        }

        $valorDiaria = (float) $quarto['preco_diaria'];
        $valorTotal = $this->calculadora->calcularValorTotal($valorDiaria, $diarias);

        return $this->reservaRepository->criarReservaAtomica([
            'id_hospede' => $entrada['id_hospede'],
            'id_quarto' => $idQuarto,
            'checkin_previsto' => $checkin,
            'checkout_previsto' => $checkout,
            'quantidade_hospedes' => $quantidadeHospedes,
            'valor_diaria' => $valorDiaria,
            'quantidade_diarias' => $diarias,
            'valor_total' => $valorTotal,
        ]);
    }
}
