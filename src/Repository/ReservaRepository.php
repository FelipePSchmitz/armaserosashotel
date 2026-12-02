<?php

declare(strict_types=1);

namespace App\Repository;

use PDO;
use Throwable;

class ReservaRepository
{
    public function __construct(
        private readonly PDO $pdo
    ) {
    }

    /**
     * @param array{
     *     id_hospede: int,
     *     id_quarto: int,
     *     checkin_previsto: string,
     *     checkout_previsto: string,
     *     quantidade_hospedes: int,
     *     valor_diaria: float,
     *     quantidade_diarias: int,
     *     valor_total: float
     * } $dados
     */
    public function criarReservaAtomica(array $dados): int
    {
        $this->pdo->beginTransaction();

        try {
            $idReserva = $this->inserirReserva($dados);
            $this->inserirReservaQuarto($idReserva, $dados);
            $this->inserirHistoricoCriacao($idReserva);

            $this->pdo->commit();

            return $idReserva;
        } catch (Throwable $excecao) {
            if ($this->pdo->inTransaction()) {
                $this->pdo->rollBack();
            }

            throw $excecao;
        }
    }

    /**
     * @param array{
     *     id_hospede: int,
     *     checkin_previsto: string,
     *     checkout_previsto: string,
     *     quantidade_hospedes: int,
     *     valor_total: float
     * } $dados
     */
    private function inserirReserva(array $dados): int
    {
        $stmt = $this->pdo->prepare(
            "INSERT INTO reserva (
                id_hospede,
                data_reserva,
                checkin_previsto,
                checkout_previsto,
                quantidade_hospedes,
                status,
                valor_total
            )
            VALUES (
                :id_hospede,
                CURRENT_TIMESTAMP,
                :checkin_previsto,
                :checkout_previsto,
                :quantidade_hospedes,
                'pendente',
                :valor_total
            )
            RETURNING id_reserva"
        );

        $stmt->execute([
            ':id_hospede' => $dados['id_hospede'],
            ':checkin_previsto' => $dados['checkin_previsto'],
            ':checkout_previsto' => $dados['checkout_previsto'],
            ':quantidade_hospedes' => $dados['quantidade_hospedes'],
            ':valor_total' => $dados['valor_total'],
        ]);

        return (int) $stmt->fetchColumn();
    }

    /**
     * @param array{
     *     id_quarto: int,
     *     valor_diaria: float,
     *     quantidade_diarias: int,
     *     valor_total: float
     * } $dados
     */
    private function inserirReservaQuarto(int $idReserva, array $dados): void
    {
        $stmt = $this->pdo->prepare(
            'INSERT INTO reserva_quarto (
                id_reserva,
                id_quarto,
                valor_diaria,
                quantidade_diarias,
                valor_total
            )
            VALUES (
                :id_reserva,
                :id_quarto,
                :valor_diaria,
                :quantidade_diarias,
                :valor_total
            )'
        );

        $stmt->execute([
            ':id_reserva' => $idReserva,
            ':id_quarto' => $dados['id_quarto'],
            ':valor_diaria' => $dados['valor_diaria'],
            ':quantidade_diarias' => $dados['quantidade_diarias'],
            ':valor_total' => $dados['valor_total'],
        ]);
    }

    private function inserirHistoricoCriacao(int $idReserva): void
    {
        $stmt = $this->pdo->prepare(
            "INSERT INTO historico_reserva (
                id_reserva,
                status_anterior,
                status_novo,
                observacao
            )
            VALUES (
                :id_reserva,
                NULL,
                'pendente',
                'Reserva criada'
            )"
        );

        $stmt->execute([':id_reserva' => $idReserva]);
    }
}
