<?php

declare(strict_types=1);

namespace App\Repository;

use PDO;

class QuartoRepository
{
    /** @var list<string> */
    private const STATUS_ATIVOS = ['pendente', 'confirmada'];

    public function __construct(
        private readonly PDO $pdo
    ) {
    }

    /**
     * @return array{id_quarto: int|string, numero: string, status: string, tipo_quarto: string, preco_diaria: float|string, capacidade: int|string}|null
     */
    public function buscarPorId(int $idQuarto): ?array
    {
        $stmt = $this->pdo->prepare(
            'SELECT
                q.id_quarto,
                q.numero,
                q.status,
                t.nome AS tipo_quarto,
                t.preco_diaria,
                t.capacidade
            FROM quarto q
            JOIN tipo_quarto t
                ON q.id_tipo_quarto = t.id_tipo_quarto
            WHERE q.id_quarto = :id_quarto'
        );

        $stmt->execute([':id_quarto' => $idQuarto]);
        $quarto = $stmt->fetch();

        return is_array($quarto) ? $quarto : null;
    }

    public function estaDisponivelNoPeriodo(int $idQuarto, string $checkin, string $checkout): bool
    {
        return !$this->possuiConflitoPeriodo($idQuarto, $checkin, $checkout);
    }

    public function possuiConflitoPeriodo(int $idQuarto, string $checkin, string $checkout): bool
    {
        $stmt = $this->pdo->prepare(
            "SELECT
                r.id_reserva,
                r.checkin_previsto,
                r.checkout_previsto,
                r.status
            FROM reserva r
            JOIN reserva_quarto rq
                ON r.id_reserva = rq.id_reserva
            WHERE rq.id_quarto = :id_quarto
              AND r.status IN ('pendente', 'confirmada')
              AND r.checkin_previsto < :checkout
              AND r.checkout_previsto > :checkin"
        );

        $stmt->execute([
            ':id_quarto' => $idQuarto,
            ':checkout' => $checkout,
            ':checkin' => $checkin,
        ]);

        foreach ($stmt->fetchAll() as $reserva) {
            if ($this->reservaConflita($reserva, $checkin, $checkout)) {
                return true;
            }
        }

        return false;
    }

    /**
     * @param array<string, mixed> $reserva
     */
    private function reservaConflita(array $reserva, string $checkin, string $checkout): bool
    {
        $status = (string) ($reserva['status'] ?? '');
        if (!in_array($status, self::STATUS_ATIVOS, true)) {
            return false;
        }

        $checkinExistente = (string) ($reserva['checkin_previsto'] ?? '');
        $checkoutExistente = (string) ($reserva['checkout_previsto'] ?? '');

        return $checkinExistente < $checkout && $checkoutExistente > $checkin;
    }
}
