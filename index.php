<?php

declare(strict_types=1);

use App\Domain\CalculadoraReserva;
use App\Repository\PainelRepository;
use App\Repository\QuartoRepository;
use App\Repository\ReservaRepository;
use App\Service\ReservaService;
use App\Support\Formatador;
use App\Validator\ReservaValidator;

if (is_file(__DIR__ . '/vendor/autoload.php')) {
    require_once __DIR__ . '/vendor/autoload.php';
}
require_once __DIR__ . '/config.php';

$mensagemErro = '';

$idHospede = '';
$idQuarto = '';
$checkin = '';
$checkout = '';
$quantidade = '';

$painelRepository = new PainelRepository($pdo);
$quartoRepository = new QuartoRepository($pdo);
$reservaRepository = new ReservaRepository($pdo);
$calculadoraReserva = new CalculadoraReserva();
$reservaValidator = new ReservaValidator($quartoRepository);
$reservaService = new ReservaService(
    $calculadoraReserva,
    $reservaValidator,
    $quartoRepository,
    $reservaRepository
);

if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST') {
    $idHospede = (string) ($_POST['id_hospede'] ?? '');
    $idQuarto = (string) ($_POST['id_quarto'] ?? '');
    $checkin = (string) ($_POST['checkin'] ?? '');
    $checkout = (string) ($_POST['checkout'] ?? '');
    $quantidade = (string) ($_POST['quantidade_hospedes'] ?? '');

    try {
        $reservaService->criarReserva($_POST);
        header('Location: index.php#reservas');
        exit;
    } catch (InvalidArgumentException | DomainException $excecao) {
        $mensagemErro = $excecao->getMessage();
    } catch (Throwable) {
        $mensagemErro = 'Não foi possível criar a reserva. Verifique os dados e tente novamente.';
    }
}

$totais = $painelRepository->obterTotaisDashboard();
$totalHoteis = $totais['hoteis'];
$totalQuartos = $totais['quartos'];
$totalHospedes = $totais['hospedes'];
$totalReservas = $totais['reservas'];

$quartos = $painelRepository->listarQuartos();
$hospedes = $painelRepository->listarHospedes();
$reservas = $painelRepository->listarReservas();
?>
<!DOCTYPE html>
<html lang="pt-br">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Armas &amp; Rosas Hotel</title>

    <link rel="stylesheet" href="styles.css">
</head>

<body>

<aside class="sidebar">

    <div class="brand">
        <h2>Armas &amp; Rosas</h2>
        <span>GRAND HOTEL</span>
    </div>

    <nav>
        <a href="#dashboard">Dashboard</a>
        <a href="#nova-reserva">Nova Reserva</a>
        <a href="#reservas">Reservas</a>
        <a href="#quartos">Quartos</a>
        <a href="#hospedes">Hóspedes</a>
    </nav>

    <div class="sidebar-footer">
        Sistema de Gerenciamento
    </div>

</aside>

<main>

    <header class="page-header">
        <div>
            <span class="eyebrow">PAINEL ADMINISTRATIVO</span>
            <h1>Bem-vindo ao Armas &amp; Rosas</h1>
            <p>Gerencie suas reservas, quartos e hóspedes.</p>
        </div>
    </header>

    <!-- DASHBOARD -->
    <section id="dashboard">

        <div class="section-heading">
            <div>
                <span class="eyebrow">VISÃO GERAL</span>
                <h2>Dashboard</h2>
            </div>
        </div>

        <div class="cards">

            <div class="card">
                <span class="card-label">Hotéis</span>
                <p><?= $totalHoteis ?></p>
            </div>

            <div class="card">
                <span class="card-label">Quartos</span>
                <p><?= $totalQuartos ?></p>
            </div>

            <div class="card">
                <span class="card-label">Hóspedes</span>
                <p><?= $totalHospedes ?></p>
            </div>

            <div class="card">
                <span class="card-label">Reservas</span>
                <p><?= $totalReservas ?></p>
            </div>

        </div>
    </section>

    <!-- NOVA RESERVA -->
    <section id="nova-reserva">

        <div class="section-heading">
            <div>
                <span class="eyebrow">HOSPEDAGEM</span>
                <h2>Nova Reserva</h2>
                <p>Preencha os dados para cadastrar uma hospedagem.</p>
            </div>
        </div>

        <form method="POST" action="index.php#nova-reserva">

            <?php if ($mensagemErro !== ''): ?>
                <div class="alert-error" role="alert">
                    <strong>Não foi possível realizar a reserva.</strong>
                    <span><?= Formatador::escapar($mensagemErro) ?></span>
                </div>
            <?php endif; ?>

            <div class="form-grid">

                <div class="form-group full">
                    <label for="id_hospede">Hóspede</label>

                    <select name="id_hospede" id="id_hospede" required>
                        <option value="">Selecione um hóspede</option>

                        <?php foreach ($hospedes as $hospede): ?>
                            <option
                                value="<?= Formatador::escapar((string) $hospede['id_hospede']) ?>"
                                <?= $idHospede === (string) $hospede['id_hospede'] ? 'selected' : '' ?>
                            >
                                <?= Formatador::escapar((string) $hospede['nome']) ?>
                            </option>
                        <?php endforeach; ?>

                    </select>
                </div>

                <div class="form-group full">
                    <label for="id_quarto">Quarto</label>

                    <select name="id_quarto" id="id_quarto" required>
                        <option value="">Selecione um quarto</option>

                        <?php foreach ($quartos as $quarto): ?>
                            <option
                                value="<?= Formatador::escapar((string) $quarto['id_quarto']) ?>"
                                <?= $idQuarto === (string) $quarto['id_quarto'] ? 'selected' : '' ?>
                            >
                                <?= Formatador::escapar(Formatador::descricaoOpcaoQuarto($quarto)) ?>
                            </option>
                        <?php endforeach; ?>

                    </select>
                </div>

                <div class="form-group">
                    <label for="checkin">Check-in</label>
                    <input
                        type="date"
                        name="checkin"
                        id="checkin"
                        value="<?= Formatador::escapar($checkin) ?>"
                        required
                    >
                </div>

                <div class="form-group">
                    <label for="checkout">Check-out</label>
                    <input
                        type="date"
                        name="checkout"
                        id="checkout"
                        value="<?= Formatador::escapar($checkout) ?>"
                        required
                    >
                </div>

                <div class="form-group full">
                    <label for="quantidade_hospedes">
                        Quantidade de hóspedes
                    </label>

                    <input
                        type="number"
                        name="quantidade_hospedes"
                        id="quantidade_hospedes"
                        min="1"
                        value="<?= Formatador::escapar($quantidade) ?>"
                        placeholder="Ex.: 2"
                        required
                    >
                </div>

            </div>

            <button type="submit" class="btn-primary">
                Cadastrar Reserva
            </button>

        </form>

    </section>

    <!-- RESERVAS -->
    <section id="reservas">

        <div class="section-heading">
            <div>
                <span class="eyebrow">GERENCIAMENTO</span>
                <h2>Reservas</h2>
                <p>Consulte as reservas cadastradas no sistema.</p>
            </div>
        </div>

        <div class="table-container">
            <table>
                <thead>
                    <tr>
                        <th scope="col">ID</th>
                        <th scope="col">Hóspede</th>
                        <th scope="col">Check-in</th>
                        <th scope="col">Check-out</th>
                        <th scope="col">Status</th>
                        <th scope="col">Valor</th>
                    </tr>
                </thead>

                <tbody>
                    <?php if (count($reservas) > 0): ?>
                        <?php foreach ($reservas as $reserva): ?>
                            <?php $classeStatus = Formatador::classeStatus((string) $reserva['status']); ?>
                            <tr>
                                <td>#<?= Formatador::escapar((string) $reserva['id_reserva']) ?></td>
                                <td><?= Formatador::escapar((string) $reserva['hospede']) ?></td>
                                <td><?= Formatador::escapar((string) $reserva['checkin_previsto']) ?></td>
                                <td><?= Formatador::escapar((string) $reserva['checkout_previsto']) ?></td>
                                <td>
                                    <span class="status <?= Formatador::escapar($classeStatus) ?>">
                                        <?= Formatador::escapar((string) $reserva['status']) ?>
                                    </span>
                                </td>
                                <td>
                                    R$ <?= Formatador::moeda((float) $reserva['valor_total']) ?>
                                </td>
                            </tr>
                        <?php endforeach; ?>
                    <?php else: ?>
                        <tr>
                            <td colspan="6" class="empty-state">
                                Nenhuma reserva cadastrada.
                            </td>
                        </tr>
                    <?php endif; ?>
                </tbody>
            </table>
        </div>

    </section>

    <!-- QUARTOS -->
    <section id="quartos">

        <div class="section-heading">
            <div>
                <span class="eyebrow">ACOMODAÇÕES</span>
                <h2>Quartos</h2>
                <p>Consulte os quartos e suas respectivas capacidades.</p>
            </div>
        </div>

        <div class="table-container">
            <table>
                <thead>
                    <tr>
                        <th scope="col">Número</th>
                        <th scope="col">Tipo</th>
                        <th scope="col">Andar</th>
                        <th scope="col">Capacidade</th>
                        <th scope="col">Status</th>
                        <th scope="col">Diária</th>
                    </tr>
                </thead>

                <tbody>
                    <?php if (count($quartos) > 0): ?>
                        <?php foreach ($quartos as $quarto): ?>
                            <tr>
                                <td><?= Formatador::escapar((string) $quarto['numero']) ?></td>
                                <td><?= Formatador::escapar((string) $quarto['tipo_quarto']) ?></td>
                                <td><?= Formatador::escapar((string) $quarto['andar']) ?></td>
                                <td>
                                    <?= Formatador::escapar((string) $quarto['capacidade']) ?>
                                    hóspedes
                                </td>
                                <td><?= Formatador::escapar((string) $quarto['status']) ?></td>
                                <td>
                                    R$ <?= Formatador::moeda((float) $quarto['preco_diaria']) ?>
                                </td>
                            </tr>
                        <?php endforeach; ?>
                    <?php else: ?>
                        <tr>
                            <td colspan="6" class="empty-state">
                                Nenhum quarto cadastrado.
                            </td>
                        </tr>
                    <?php endif; ?>
                </tbody>
            </table>
        </div>

    </section>

    <!-- HÓSPEDES -->
    <section id="hospedes">

        <div class="section-heading">
            <div>
                <span class="eyebrow">CADASTROS</span>
                <h2>Hóspedes</h2>
                <p>Consulte os hóspedes cadastrados no sistema.</p>
            </div>
        </div>

        <div class="table-container">
            <table>
                <thead>
                    <tr>
                        <th scope="col">Nome</th>
                        <th scope="col">CPF</th>
                        <th scope="col">E-mail</th>
                        <th scope="col">Telefone</th>
                    </tr>
                </thead>

                <tbody>
                    <?php if (count($hospedes) > 0): ?>
                        <?php foreach ($hospedes as $hospede): ?>
                            <tr>
                                <td><?= Formatador::escapar((string) $hospede['nome']) ?></td>
                                <td><?= Formatador::escapar((string) $hospede['cpf']) ?></td>
                                <td><?= Formatador::escapar((string) $hospede['email']) ?></td>
                                <td><?= Formatador::escapar((string) $hospede['telefone']) ?></td>
                            </tr>
                        <?php endforeach; ?>
                    <?php else: ?>
                        <tr>
                            <td colspan="4" class="empty-state">
                                Nenhum hóspede cadastrado.
                            </td>
                        </tr>
                    <?php endif; ?>
                </tbody>
            </table>
        </div>

    </section>

    <footer>
        Armas &amp; Rosas Hotel — Sistema de Gerenciamento
    </footer>

</main>

</body>
</html>
