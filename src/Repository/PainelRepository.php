<?php

declare(strict_types=1);

namespace App\Repository;

use PDO;

class PainelRepository
{
    public function __construct(
        private readonly PDO $pdo
    ) {
    }

    /**
     * @return array{hoteis: int, quartos: int, hospedes: int, reservas: int}
     */
    public function obterTotaisDashboard(): array
    {
        $stmt = $this->pdo->query(
            'SELECT
                (SELECT COUNT(*) FROM hotel) AS total_hoteis,
                (SELECT COUNT(*) FROM quarto) AS total_quartos,
                (SELECT COUNT(*) FROM hospede) AS total_hospedes,
                (SELECT COUNT(*) FROM reserva) AS total_reservas'
        );

        $linha = $stmt !== false ? $stmt->fetch() : false;
        $dados = is_array($linha) ? $linha : [];

        return [
            'hoteis' => (int) ($dados['total_hoteis'] ?? 0),
            'quartos' => (int) ($dados['total_quartos'] ?? 0),
            'hospedes' => (int) ($dados['total_hospedes'] ?? 0),
            'reservas' => (int) ($dados['total_reservas'] ?? 0),
        ];
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public function listarHoteis(): array
    {
        $stmt = $this->pdo->query(
            'SELECT
                id_hotel,
                nome,
                cnpj,
                telefone,
                email,
                endereco,
                cidade,
                estado,
                cep,
                ativo
            FROM hotel
            ORDER BY id_hotel'
        );

        return $stmt !== false ? $stmt->fetchAll() : [];
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public function listarQuartos(): array
    {
        $stmt = $this->pdo->query(
            'SELECT
                q.id_quarto,
                q.id_hotel,
                q.id_tipo_quarto,
                q.numero,
                q.andar,
                q.status,
                t.nome AS tipo_quarto,
                t.preco_diaria,
                t.capacidade
            FROM quarto q
            JOIN tipo_quarto t
                ON q.id_tipo_quarto = t.id_tipo_quarto
            ORDER BY q.numero, q.id_quarto'
        );

        return $stmt !== false ? $stmt->fetchAll() : [];
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public function listarHospedes(): array
    {
        $stmt = $this->pdo->query(
            'SELECT
                id_hospede,
                nome,
                cpf,
                email,
                telefone
            FROM hospede
            ORDER BY nome'
        );

        return $stmt !== false ? $stmt->fetchAll() : [];
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public function listarReservas(): array
    {
        $stmt = $this->pdo->query(
            'SELECT
                r.id_reserva,
                r.id_hospede,
                r.data_reserva,
                r.checkin_previsto,
                r.checkout_previsto,
                r.quantidade_hospedes,
                r.status,
                r.valor_total,
                h.nome AS hospede
            FROM reserva r
            JOIN hospede h
                ON r.id_hospede = h.id_hospede
            ORDER BY r.data_reserva DESC, r.id_reserva DESC'
        );

        return $stmt !== false ? $stmt->fetchAll() : [];
    }
}
