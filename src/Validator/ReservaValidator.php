<?php

declare(strict_types=1);

namespace App\Validator;

use App\Repository\QuartoRepository;
use DomainException;
use InvalidArgumentException;

class ReservaValidator
{
    private const STATUS_DISPONIVEL = 'disponivel';
    private const ERRO_QUARTO_INVALIDO = 'Quarto inválido. Selecione um quarto disponível.';

    public function __construct(
        private readonly QuartoRepository $quartoRepository
    ) {
    }

    /**
     * @param array<string, mixed> $dados
     * @return array{id_hospede: int, id_quarto: int, quantidade_hospedes: int}
     */
    public function validarDadosEntrada(array $dados): array
    {
        return [
            'id_hospede' => $this->validarIdHospede($dados['id_hospede'] ?? null),
            'id_quarto' => $this->validarIdQuarto($dados['id_quarto'] ?? null),
            'quantidade_hospedes' => $this->validarQuantidadeHospedes($dados['quantidade_hospedes'] ?? null),
        ];
    }

    public function validarIdHospede(mixed $idHospede): int
    {
        return $this->validarInteiroPositivo($idHospede, 'Selecione um hóspede válido.');
    }

    public function validarIdQuarto(mixed $idQuarto): int
    {
        return $this->validarInteiroPositivo($idQuarto, self::ERRO_QUARTO_INVALIDO);
    }

    public function validarQuantidadeHospedes(mixed $quantidade): int
    {
        return $this->validarInteiroPositivo($quantidade, 'Informe uma quantidade válida de hóspedes.');
    }

    /**
     * @return array{id_quarto: int|string, numero: string, status: string, tipo_quarto: string, preco_diaria: float|string, capacidade: int|string}
     */
    public function validarQuartoDisponivelECapacidade(int $idQuarto, int $quantidadeHospedes): array
    {
        $idQuartoValido = $this->validarIdQuarto($idQuarto);
        $quantidadeValida = $this->validarQuantidadeHospedes($quantidadeHospedes);

        $quarto = $this->quartoRepository->buscarPorId($idQuartoValido);
        if ($quarto === null) {
            throw new DomainException(self::ERRO_QUARTO_INVALIDO);
        }

        $status = strtolower(trim((string) $quarto['status']));
        if ($status !== self::STATUS_DISPONIVEL) {
            throw new DomainException('Este quarto não está disponível para reserva no momento.');
        }

        $capacidade = (int) $quarto['capacidade'];
        if ($quantidadeValida > $capacidade) {
            throw new DomainException(
                sprintf('Capacidade excedida! Este quarto comporta no máximo %d hóspede(s).', $capacidade)
            );
        }

        return $quarto;
    }

    private function validarInteiroPositivo(mixed $valor, string $mensagemErro): int
    {
        if (!is_int($valor) && !is_string($valor)) {
            throw new InvalidArgumentException($mensagemErro);
        }

        $inteiro = filter_var($valor, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
        if ($inteiro === false) {
            throw new InvalidArgumentException($mensagemErro);
        }

        return $inteiro;
    }
}
