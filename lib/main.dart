import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import 'finance_data.dart';
import 'finance_store.dart';

const _ink = Color(0xFF17324D);
const _muted = Color(0xFF758396);
const _green = Color(0xFF1F9D78);
const _canvas = Color(0xFFF4F7F9);

void main() {
  runApp(const MoneyApp());
}

class MoneyApp extends StatelessWidget {
  const MoneyApp({super.key, this.authenticate, this.store});

  final Future<bool> Function()? authenticate;
  final FinanceStore? store;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: _green,
        primary: _green,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: _canvas,
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: _canvas,
        foregroundColor: _ink,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _canvas,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _green, width: 1.5),
        ),
      ),
    );

    return MaterialApp(
      title: 'Mi dinero',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: _AppGate(
        authenticate: authenticate ?? _authenticateWithDevice,
        store: store ?? FinanceStore(),
      ),
    );
  }

  Future<bool> _authenticateWithDevice() {
    return LocalAuthentication().authenticate(
      localizedReason: 'Desbloquea Mi dinero para ver tus registros.',
      biometricOnly: false,
      persistAcrossBackgrounding: true,
    );
  }
}

class _AppGate extends StatefulWidget {
  const _AppGate({required this.authenticate, required this.store});

  final Future<bool> Function() authenticate;
  final FinanceStore store;

  @override
  State<_AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<_AppGate> {
  bool _unlocked = false;

  @override
  Widget build(BuildContext context) {
    if (_unlocked) return FinanceHome(store: widget.store);
    return LockScreen(
      authenticate: widget.authenticate,
      onUnlocked: () => setState(() => _unlocked = true),
    );
  }
}

class LockScreen extends StatefulWidget {
  const LockScreen({
    super.key,
    required this.authenticate,
    required this.onUnlocked,
  });

  final Future<bool> Function() authenticate;
  final VoidCallback onUnlocked;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  bool _busy = false;
  String? _message;

  Future<void> _unlock() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final authenticated = await widget.authenticate();
      if (!mounted) return;
      if (authenticated) {
        widget.onUnlocked();
      } else {
        setState(
          () => _message =
              'No se pudo verificar tu identidad. Inténtalo de nuevo.',
        );
      }
    } on LocalAuthException {
      if (mounted) {
        setState(
          () => _message = 'No fue posible abrir la autenticación del dispositivo. Revisa que tenga una huella o código configurado.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: _green.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: _green,
                      size: 42,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Mi dinero',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(color: _ink, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Tus deudas, inversiones y apartados, en un solo lugar.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _muted, height: 1.5, fontSize: 15),
                  ),
                  const SizedBox(height: 42),
                  Icon(
                    Icons.fingerprint_rounded,
                    size: 74,
                    color: _green.withValues(alpha: .85),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Desbloquea de forma segura',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Usa tu huella o el código de desbloqueo del teléfono.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _muted, height: 1.4),
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _unlock,
                      icon: _busy
                          ? const SizedBox(
                              height: 19,
                              width: 19,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.lock_open_rounded),
                      label: Text(_busy ? 'Verificando…' : 'Desbloquear'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _ink,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  if (_message != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _message!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFFB54747)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FinanceHome extends StatefulWidget {
  const FinanceHome({super.key, required this.store});

  final FinanceStore store;

  @override
  State<FinanceHome> createState() => _FinanceHomeState();
}

class _FinanceHomeState extends State<FinanceHome> {
  FinanceData? _data;
  Object? _loadError;
  bool _loading = true;
  int _section = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final loaded = await widget.store.load();
      final (data, changed) = loaded.applyDailyFundInterest();
      if (changed) {
        await widget.store.save(data);
      }
      if (mounted) setState(() => _data = data);
    } catch (error) {
      if (mounted) setState(() => _loadError = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool> _save(FinanceData next) async {
    try {
      await widget.store.save(next);
      if (mounted) setState(() => _data = next);
      return true;
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudieron guardar los cambios: $error')),
        );
      }
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_loadError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 42, color: _muted),
                const SizedBox(height: 12),
                const Text(
                  'No se pudieron cargar tus datos.',
                  style: TextStyle(color: _ink, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text('Detalle: $_loadError', textAlign: TextAlign.center),
                const SizedBox(height: 18),
                FilledButton(onPressed: _load, child: const Text('Reintentar')),
              ],
            ),
          ),
        ),
      );
    }

    final data = _data!;
    final loanAlerts = _activeLoanAlerts(data);
    final sectionInfo = switch (_section) {
      0 => ('Deudas', 'Controla tus saldos y registra cada pago.'),
      1 => ('Inversiones', 'Lleva el registro de tus compras y ventas.'),
      2 => ('Apartados', 'Registra dónde guardas tu dinero.'),
      _ => ('Préstamos', 'Gestiona préstamos, intereses, moratorios y cobros.'),
    };

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.account_balance_wallet_rounded, color: _green),
            const SizedBox(width: 9),
            Text(
              'Mi dinero',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: _ink, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: _buildSection(data, sectionInfo.$1, sectionInfo.$2),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addForSection(data),
        backgroundColor: _ink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(switch (_section) {
          0 => 'Nueva deuda',
          1 => 'Registrar movimiento',
          2 => 'Agregar dinero',
          _ => 'Nuevo préstamo',
        }),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _section,
        onDestinationSelected: (index) => setState(() => _section = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.credit_card_outlined),
            selectedIcon: Icon(Icons.credit_card_rounded),
            label: 'Deudas',
          ),
          const NavigationDestination(
            icon: Icon(Icons.show_chart_rounded),
            label: 'Inversiones',
          ),
          const NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings_rounded),
            label: 'Apartados',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: loanAlerts.isNotEmpty,
              label: Text('${loanAlerts.length}'),
              child: const Icon(Icons.handshake_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: loanAlerts.isNotEmpty,
              label: Text('${loanAlerts.length}'),
              child: const Icon(Icons.handshake_rounded),
            ),
            label: 'Préstamos',
          ),
        ],
      ),
    );
  }

  Widget _buildSection(FinanceData data, String title, String subtitle) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 108),
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: _ink, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 5),
        Text(subtitle, style: const TextStyle(color: _muted)),
        const SizedBox(height: 20),
        if (_section == 0) _debtsSection(data),
        if (_section == 1) _investmentsSection(data),
        if (_section == 2) _fundsSection(data),
        if (_section == 3) _loansSection(data),
      ],
    );
  }

  Widget _summaryCard({
    required String label,
    required String value,
    required IconData icon,
    String? footnote,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_ink, Color(0xFF28506C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 9),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (footnote != null) ...[
                  const SizedBox(height: 7),
                  Text(footnote, style: const TextStyle(color: Colors.white70)),
                ],
              ],
            ),
          ),
          Icon(icon, size: 39, color: const Color(0xFF9FE5D1)),
        ],
      ),
    );
  }

  Widget _debtsSection(FinanceData data) {
    final total = data.debts.fold<int>(0, (sum, debt) => sum + debt.balance);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _summaryCard(
          label: 'Deuda total',
          value: formatMoney(total),
          icon: Icons.receipt_long_rounded,
          footnote:
              '${data.debts.length} ${data.debts.length == 1 ? 'deuda' : 'deudas'} registradas',
        ),
        const SizedBox(height: 25),
        _sectionLabel('Mis deudas'),
        const SizedBox(height: 10),
        if (data.debts.isEmpty)
          _emptyCard(
            icon: Icons.credit_card_outlined,
            title: 'Aún no tienes deudas',
            detail: 'Agrega una deuda para empezar a llevar el control.',
          )
        else
          ...data.debts.map((debt) => _debtTile(data, debt)),
      ],
    );
  }

  Widget _debtTile(FinanceData data, DebtAccount debt) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showDebtDetails(data, debt),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 14, 8, 14),
          child: Row(
            children: [
              _iconBox(Icons.credit_card_rounded, const Color(0xFF41677F)),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      debt.name,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatMoney(debt.balance),
                      style: const TextStyle(color: _muted),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Aumentar o pagar deuda',
                onPressed: () => _changeDebt(data, debt),
                icon: const Icon(Icons.more_horiz_rounded, color: _ink),
              ),
              IconButton(
                tooltip: 'Eliminar deuda',
                onPressed: () => _confirmAndDeleteDebt(data, debt),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFC36A50),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: _muted),
              const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _investmentsSection(FinanceData data) {
    final buys = data.investments
        .where((movement) => movement.type == InvestmentType.buy)
        .fold<int>(0, (sum, movement) => sum + movement.amount);
    final sells = data.investments
        .where((movement) => movement.type == InvestmentType.sell)
        .fold<int>(0, (sum, movement) => sum + movement.amount);
    final companies = <String, List<InvestmentMovement>>{};
    for (final movement in data.investments) {
      final key = movement.company.trim().toLowerCase();
      companies.putIfAbsent(key, () => []).add(movement);
    }
    final positions = companies.values.toList()
      ..sort(
        (a, b) => a.first.company.toLowerCase().compareTo(
          b.first.company.toLowerCase(),
        ),
      );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _summaryCard(
          label: 'Compras registradas',
          value: formatMoney(buys),
          icon: Icons.trending_up_rounded,
          footnote:
              '${formatMoney(sells)} en ventas · ${data.investments.length} movimientos',
        ),
        const SizedBox(height: 25),
        _sectionLabel('Mis inversiones'),
        const SizedBox(height: 10),
        if (positions.isEmpty)
          _emptyCard(
            icon: Icons.show_chart_rounded,
            title: 'Sin inversiones todavía',
            detail: 'Registra una compra para crear tu primera inversión.',
          )
        else
          ...positions.map((movements) {
            final company = movements.first.company;
            return _investmentPositionTile(
              data,
              company,
              _sharesForCompany(data.investments, company),
              movements,
            );
          }),
      ],
    );
  }

  double _sharesForCompany(List<InvestmentMovement> movements, String company) {
    final shares = _netSharesForCompany(movements, company);
    return shares < 0 ? 0 : shares;
  }

  Widget _investmentPositionTile(
    FinanceData data,
    String company,
    double shares,
    List<InvestmentMovement> movements,
  ) {
    final latest = [...movements]..sort((a, b) => b.date.compareTo(a.date));
    final transactionCount = movements.length;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showInvestmentDetails(data, company),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              _iconBox(Icons.show_chart_rounded, _green),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      company,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${shares.toStringAsFixed(4)} acciones · $transactionCount ${transactionCount == 1 ? 'movimiento' : 'movimientos'}',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Último: ${formatDate(latest.first.date)}',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Eliminar inversión',
                onPressed: () => _confirmAndDeleteInvestment(data, company),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFC36A50),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: _muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fundsSection(FinanceData data) {
    final total = data.funds.fold<int>(0, (sum, fund) => sum + fund.balance);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _summaryCard(
          label: 'Dinero en apartados',
          value: formatMoney(total),
          icon: Icons.savings_rounded,
          footnote:
              '${data.funds.length} ${data.funds.length == 1 ? 'apartado' : 'apartados'}',
        ),
        const SizedBox(height: 25),
        _sectionLabel('Dónde está mi dinero'),
        const SizedBox(height: 10),
        if (data.funds.isEmpty)
          _emptyCard(
            icon: Icons.savings_outlined,
            title: 'Crea tu primer apartado',
            detail: 'Agrega dinero e indica la aplicación y el concepto.',
          )
        else
          ...data.funds.map((fund) => _fundTile(data, fund)),
      ],
    );
  }

  Widget _fundTile(FinanceData data, FundAccount fund) {
    final movements =
        data.fundMovements
            .where((movement) => movement.fundId == fund.id)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final latest = movements.isEmpty ? null : movements.first;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showFundDetails(data, fund),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              _iconBox(Icons.account_balance_rounded, _green),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fund.name,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      latest == null
                          ? 'Sin movimientos'
                          : '${latest.concept} · ${formatDate(latest.date)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                    if (fund.annualInterestRate > 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Rendimiento: ${_formatRate(fund.annualInterestRate)}% anual',
                        style: const TextStyle(
                          color: _green,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatMoney(fund.balance),
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                tooltip: 'Eliminar apartado',
                onPressed: () => _confirmAndDeleteFund(data, fund),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFC36A50),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: _muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) => Text(
    label,
    style: const TextStyle(
      color: _ink,
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
  );

  Widget _detailMovement({
    required String title,
    required String subtitle,
    required int amount,
  }) {
    final positive = amount >= 0;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: _iconBox(
          positive ? Icons.add_rounded : Icons.remove_rounded,
          positive ? _green : const Color(0xFFC36A50),
        ),
        title: Text(title, style: const TextStyle(color: _ink)),
        subtitle: Text(subtitle, style: const TextStyle(color: _muted)),
        trailing: Text(
          '${positive ? '+' : '-'}${formatMoney(amount.abs())}',
          style: TextStyle(
            color: positive ? _green : const Color(0xFFC36A50),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Future<void> _showFundDetails(FinanceData data, FundAccount fund) async {
    final currentData = _data ?? data;
    final currentFund =
        currentData.funds.where((item) => item.id == fund.id).firstOrNull ??
        fund;
    final movements =
        currentData.fundMovements
            .where((movement) => movement.fundId == currentFund.id)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final annualRate = currentFund.annualInterestRate / 100;
    final estimatedDaily = (currentFund.balance * annualRate / 360).floor();
    final gain6Months = currentFund.annualInterestRate > 0
        ? (currentFund.balance * annualRate / 2).round()
        : 0;
    final gain1Year = currentFund.annualInterestRate > 0
        ? (currentFund.balance * annualRate).round()
        : 0;
    final projected6Months = currentFund.balance + gain6Months;
    final projected1Year = currentFund.balance + gain1Year;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * .86,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentFund.name,
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Saldo actual · ${formatMoney(currentFund.balance)}',
                            style: const TextStyle(color: _muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Agregar dinero',
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _addFundMovement(_data ?? currentData);
                      },
                      icon: const Icon(Icons.add_circle_outline, color: _green),
                    ),
                    IconButton(
                      tooltip: 'Eliminar apartado',
                      onPressed: () async {
                        final deleted = await _confirmAndDeleteFund(
                          _data ?? currentData,
                          currentFund,
                        );
                        if (deleted && sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
                      },
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFC36A50),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cerrar detalle',
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close_rounded, color: _muted),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Rendimiento anual',
                                  style: TextStyle(
                                    color: _ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    Navigator.pop(sheetContext);
                                    await _editFundInterestRate(
                                      _data ?? currentData,
                                      currentFund,
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.percent_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    currentFund.annualInterestRate > 0
                                        ? 'Modificar tasa'
                                        : 'Configurar tasa',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            if (currentFund.annualInterestRate <= 0)
                              const Text(
                                'Sin tasa configurada. Agrega un porcentaje anual para sumar rendimiento diario.',
                                style: TextStyle(color: _muted, fontSize: 12),
                              )
                            else ...[
                              _loanInfoRow(
                                'Tasa anual vigente',
                                '${_formatRate(currentFund.annualInterestRate)}% anual',
                                valueColor: _green,
                              ),
                              _loanInfoRow(
                                'Interés diario estimado',
                                '+${formatMoney(estimatedDaily)}',
                                valueColor: _green,
                              ),
                              const Divider(height: 16),
                              _loanInfoRow(
                                'Proyección a 6 meses',
                                '${formatMoney(projected6Months)} (+${formatMoney(projected6Months - currentFund.balance)})',
                                bold: true,
                              ),
                              _loanInfoRow(
                                'Proyección a 1 año',
                                '${formatMoney(projected1Year)} (+${formatMoney(projected1Year - currentFund.balance)})',
                                bold: true,
                                valueColor: _green,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      child: Text(
                        'Detalle de movimientos',
                        style: TextStyle(
                          color: _ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (movements.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Text(
                            'Todavía no hay movimientos en esta cuenta.',
                            style: TextStyle(color: _muted),
                          ),
                        ),
                      )
                    else
                      ...movements.map(
                        (movement) => _detailMovement(
                          title: movement.concept,
                          subtitle: formatDateTime(movement.date),
                          amount: movement.amount,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editFundInterestRate(
    FinanceData data,
    FundAccount fund,
  ) async {
    final rateController = TextEditingController(
      text: fund.annualInterestRate > 0
          ? _formatRate(fund.annualInterestRate)
          : '',
    );
    String? validationMessage;

    final newRate = await showDialog<double>(
      context: context,
      builder: (dialogContext) => _ControllerLifetime(
        controllers: [rateController],
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text('Interés anual · ${fund.name}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: rateController,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Tasa de interés anual (%)',
                    hintText: 'Ej. 13',
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'El porcentaje se dividirá por día y aplicará a partir de hoy para los días posteriores.',
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
                if (validationMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    validationMessage!,
                    style: const TextStyle(
                      color: Color(0xFFC36A50),
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () {
                  final raw = rateController.text.trim().replaceAll(',', '.');
                  final parsed = raw.isEmpty ? 0.0 : double.tryParse(raw);
                  if (parsed == null || parsed < 0) {
                    setDialogState(
                      () => validationMessage = 'Ingresa un porcentaje válido.',
                    );
                    return;
                  }
                  Navigator.pop(dialogContext, parsed);
                },
                child: const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
    if (newRate == null) return;

    final (settledData, _) = data.applyDailyFundInterest();
    final today = _dateOnly(DateTime.now());
    final updatedFunds = settledData.funds
        .map(
          (item) => item.id == fund.id
              ? item.copyWith(
                  annualInterestRate: newRate,
                  lastInterestDate: today,
                )
              : item,
        )
        .toList();
    final saved = await _save(settledData.copyWith(funds: updatedFunds));
    if (saved && mounted) {
      final updatedFund = updatedFunds.firstWhere((item) => item.id == fund.id);
      await _showFundDetails(_data ?? settledData, updatedFund);
    }
  }

  Future<void> _showDebtDetails(FinanceData data, DebtAccount debt) async {
    final movements =
        data.debtMovements
            .where((movement) => movement.debtId == debt.id)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * .82,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            debt.name,
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Saldo pendiente · ${formatMoney(debt.balance)}',
                            style: const TextStyle(color: _muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Aumentar o pagar deuda',
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _changeDebt(_data ?? data, debt);
                      },
                      icon: const Icon(Icons.edit_note_rounded, color: _green),
                    ),
                    IconButton(
                      tooltip: 'Eliminar deuda',
                      onPressed: () async {
                        final deleted = await _confirmAndDeleteDebt(
                          _data ?? data,
                          debt,
                        );
                        if (deleted && sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
                      },
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFC36A50),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cerrar detalle',
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close_rounded, color: _muted),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Text(
                  'Detalle de movimientos',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: movements.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay movimientos anteriores registrados.',
                          style: TextStyle(color: _muted),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        children: [
                          ...movements.map(
                            (movement) => _detailMovement(
                              title: movement.concept,
                              subtitle: formatDateTime(movement.date),
                              amount: movement.amount,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showInvestmentDetails(FinanceData data, String company) async {
    final movements =
        data.investments
            .where(
              (movement) =>
                  movement.company.trim().toLowerCase() ==
                  company.trim().toLowerCase(),
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final shares = _sharesForCompany(data.investments, company);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * .86,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            company,
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${shares.toStringAsFixed(4)} acciones disponibles',
                            style: const TextStyle(color: _muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Comprar más',
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _addInvestment(
                          _data ?? data,
                          companyName: company,
                          initialType: InvestmentType.buy,
                        );
                      },
                      icon: const Icon(Icons.add_circle_outline, color: _green),
                    ),
                    IconButton(
                      tooltip: 'Vender acciones',
                      onPressed: shares <= 0
                          ? null
                          : () {
                              Navigator.pop(sheetContext);
                              _addInvestment(
                                _data ?? data,
                                companyName: company,
                                initialType: InvestmentType.sell,
                              );
                            },
                      icon: const Icon(
                        Icons.sell_outlined,
                        color: Color(0xFFC36A50),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Eliminar inversión',
                      onPressed: () async {
                        final deleted = await _confirmAndDeleteInvestment(
                          _data ?? data,
                          company,
                        );
                        if (deleted && sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
                      },
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFC36A50),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cerrar detalle',
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close_rounded, color: _muted),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Text(
                  'Detalle de movimientos',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: movements.isEmpty
                    ? const Center(
                        child: Text(
                          'Todavía no hay movimientos en esta inversión.',
                          style: TextStyle(color: _muted),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        children: [
                          ...movements.map(
                            _investmentMovementTile,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _investmentMovementTile(InvestmentMovement movement) {
    final isBuy = movement.type == InvestmentType.buy;
    final shares = movement.amount / movement.sharePrice;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: _iconBox(
          isBuy ? Icons.north_east_rounded : Icons.south_west_rounded,
          isBuy ? _green : const Color(0xFFC36A50),
        ),
        title: Text(
          '${isBuy ? 'Compra' : 'Venta'} · ${formatMoney(movement.amount)}',
          style: const TextStyle(color: _ink, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${formatDateTime(movement.date)}\n'
          '${shares.toStringAsFixed(4)} acciones · ${formatMoney(movement.sharePrice)} por acción',
          style: const TextStyle(color: _muted, height: 1.5),
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _iconBox(IconData icon, Color color) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }

  Widget _emptyCard({
    required IconData icon,
    required String title,
    required String detail,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: _green),
          const SizedBox(height: 11),
          Text(
            title,
            style: const TextStyle(color: _ink, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, height: 1.4),
          ),
        ],
      ),
    );
  }

  Future<void> _addForSection(FinanceData data) async {
    switch (_section) {
      case 0:
        await _addDebt(data);
      case 1:
        await _addInvestment(data);
      case 2:
        await _addFundMovement(data);
      case 3:
        await _addLoan(data);
    }
  }

  Future<void> _addDebt(FinanceData data) async {
    final name = TextEditingController();
    final amount = TextEditingController();
    final result = await showDialog<(String, int)>(
      context: context,
      builder: (context) => _ControllerLifetime(
        controllers: [name, amount],
        child: AlertDialog(
          title: const Text('Nueva deuda'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la deuda',
                ),
              ),
              const SizedBox(height: 12),
              _amountField(amount, label: 'Saldo actual (opcional)'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final parsed = amount.text.trim().isEmpty
                    ? 0
                    : parseMoney(amount.text);
                if (name.text.trim().isEmpty || parsed == null || parsed < 0) {
                  _showMessage('Escribe un nombre y un monto válido.');
                  return;
                }
                Navigator.pop(context, (name.text.trim(), parsed));
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    if (result == null || !mounted) return;

    final debtId = newId();
    final next = data.copyWith(
      debts: [
        ...data.debts,
        DebtAccount(id: debtId, name: result.$1, balance: result.$2),
      ],
      debtMovements: result.$2 == 0
          ? data.debtMovements
          : [
              ...data.debtMovements,
              DebtMovement(
                id: newId(),
                debtId: debtId,
                amount: result.$2,
                concept: 'Saldo inicial',
                date: DateTime.now(),
              ),
            ],
    );
    await _save(next);
  }

  Future<void> _changeDebt(FinanceData data, DebtAccount debt) async {
    final amount = TextEditingController();
    var isPayment = true;
    String? selectedFundId = data.funds.isEmpty ? null : data.funds.first.id;
    String? validationMessage;

    final result = await showDialog<_DebtChangeDraft>(
      context: context,
      builder: (context) => _ControllerLifetime(
        controllers: [amount],
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(debt.name),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<bool>(
                  initialValue: isPayment,
                  decoration: const InputDecoration(labelText: 'Movimiento'),
                  items: const [
                    DropdownMenuItem(
                      value: true,
                      child: Text('Registrar pago'),
                    ),
                    DropdownMenuItem(
                      value: false,
                      child: Text('Aumentar deuda'),
                    ),
                  ],
                  onChanged: (value) => setDialogState(() {
                    isPayment = value ?? true;
                    validationMessage = null;
                  }),
                ),
                const SizedBox(height: 12),
                _amountField(
                  amount,
                  label: isPayment ? 'Monto del pago' : 'Monto que se agrega',
                ),
                if (isPayment) ...[
                  const SizedBox(height: 12),
                  if (data.funds.isEmpty)
                    const Text(
                      'Primero crea un apartado para registrar de dónde sale el pago.',
                      style: TextStyle(color: _muted),
                    )
                  else
                    DropdownButtonFormField<String>(
                      initialValue: selectedFundId,
                      decoration: const InputDecoration(
                        labelText: 'Pagar desde',
                      ),
                      items: data.funds
                          .map(
                            (fund) => DropdownMenuItem(
                              value: fund.id,
                              child: Text(
                                '${fund.name} · ${formatMoney(fund.balance)}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setDialogState(() => selectedFundId = value),
                    ),
                ],
                if (validationMessage != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    validationMessage!,
                    style: const TextStyle(color: Color(0xFFB54747)),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () {
                  final cents = parseMoney(amount.text);
                  final fund = data.funds
                      .where((item) => item.id == selectedFundId)
                      .firstOrNull;
                  if (cents == null || cents <= 0) {
                    setDialogState(
                      () =>
                          validationMessage = 'Escribe un monto mayor a cero.',
                    );
                    return;
                  }
                  if (isPayment && fund == null) {
                    setDialogState(
                      () => validationMessage = 'Selecciona un apartado.',
                    );
                    return;
                  }
                  if (isPayment && cents > debt.balance) {
                    setDialogState(
                      () => validationMessage =
                          'El pago no puede superar el saldo de la deuda.',
                    );
                    return;
                  }
                  if (isPayment && cents > fund!.balance) {
                    setDialogState(
                      () => validationMessage =
                          'El apartado no tiene saldo suficiente.',
                    );
                    return;
                  }
                  Navigator.pop(
                    context,
                    _DebtChangeDraft(
                      amount: cents,
                      isPayment: isPayment,
                      fund: fund,
                    ),
                  );
                },
                child: const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
    if (result == null || !mounted) return;

    final changedDebt = debt.copyWith(
      balance: result.isPayment
          ? debt.balance - result.amount
          : debt.balance + result.amount,
    );
    final debts = data.debts
        .map((item) => item.id == debt.id ? changedDebt : item)
        .toList();
    final debtMovementId = newId();
    final fundMovementId = result.isPayment ? newId() : null;
    final debtMovement = DebtMovement(
      id: debtMovementId,
      debtId: debt.id,
      amount: result.isPayment ? -result.amount : result.amount,
      concept: result.isPayment
          ? 'Pago${result.fund == null ? '' : ' desde ${result.fund!.name}'}'
          : 'Aumento de deuda',
      date: DateTime.now(),
      fundMovementId: fundMovementId,
    );
    var funds = data.funds;
    var movements = data.fundMovements;
    if (result.isPayment) {
      final fund = result.fund!;
      funds = data.funds
          .map(
            (item) => item.id == fund.id
                ? item.copyWith(balance: item.balance - result.amount)
                : item,
          )
          .toList();
      movements = [
        ...data.fundMovements,
        FundMovement(
          id: fundMovementId!,
          fundId: fund.id,
          amount: -result.amount,
          concept: 'Pago a ${debt.name}',
          date: DateTime.now(),
          debtMovementId: debtMovementId,
        ),
      ];
    }
    await _save(
      data.copyWith(
        debts: debts,
        debtMovements: [...data.debtMovements, debtMovement],
        funds: funds,
        fundMovements: movements,
      ),
    );
  }

  Future<void> _addInvestment(
    FinanceData data, {
    String? companyName,
    InvestmentType initialType = InvestmentType.buy,
  }) async {
    final company = TextEditingController(text: companyName);
    final amount = TextEditingController();
    final sharePrice = TextEditingController();
    var type = initialType;
    String? validationMessage;

    final result = await showDialog<InvestmentMovement>(
      context: context,
      builder: (context) => _ControllerLifetime(
        controllers: [company, amount, sharePrice],
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(
              type == InvestmentType.buy
                  ? 'Registrar compra'
                  : 'Registrar venta',
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<InvestmentType>(
                    initialValue: type,
                    decoration: const InputDecoration(labelText: 'Movimiento'),
                    items: const [
                      DropdownMenuItem(
                        value: InvestmentType.buy,
                        child: Text('Compra'),
                      ),
                      DropdownMenuItem(
                        value: InvestmentType.sell,
                        child: Text('Venta'),
                      ),
                    ],
                    onChanged: (value) => setDialogState(
                      () => type = value ?? InvestmentType.buy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: company,
                    autofocus: companyName == null,
                    readOnly: companyName != null,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) =>
                        setDialogState(() => validationMessage = null),
                    decoration: const InputDecoration(
                      labelText: 'Empresa o emisora',
                      hintText: 'Ej. Apple',
                    ),
                  ),
                  const SizedBox(height: 12),
                  _amountField(amount, label: 'Monto de la operación'),
                  const SizedBox(height: 12),
                  _amountField(sharePrice, label: 'Precio por acción'),
                  if (type == InvestmentType.sell) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Disponibles: ${_sharesForCompany(data.investments, company.text).toStringAsFixed(4)} acciones',
                        style: const TextStyle(color: _muted, fontSize: 12),
                      ),
                    ),
                  ],
                  if (validationMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      validationMessage!,
                      style: const TextStyle(color: Color(0xFFB54747)),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () {
                  final amountCents = parseMoney(amount.text);
                  final priceCents = parseMoney(sharePrice.text);
                  if (company.text.trim().isEmpty ||
                      amountCents == null ||
                      amountCents <= 0 ||
                      priceCents == null ||
                      priceCents <= 0) {
                    setDialogState(
                      () => validationMessage =
                          'Completa la empresa y usa montos mayores a cero.',
                    );
                    return;
                  }
                  final shares = amountCents / priceCents;
                  final availableShares = _sharesForCompany(
                    data.investments,
                    company.text,
                  );
                  if (type == InvestmentType.sell &&
                      shares > availableShares + 0.0000001) {
                    setDialogState(
                      () => validationMessage =
                          'No puedes vender ${shares.toStringAsFixed(4)} acciones. '
                          'Solo tienes ${availableShares.toStringAsFixed(4)}.',
                    );
                    return;
                  }
                  Navigator.pop(
                    context,
                    InvestmentMovement(
                      id: newId(),
                      type: type,
                      company: company.text.trim(),
                      amount: amountCents,
                      sharePrice: priceCents,
                      date: DateTime.now(),
                    ),
                  );
                },
                child: const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
    if (result == null || !mounted) return;
    await _save(data.copyWith(investments: [...data.investments, result]));
  }

  Future<void> _addFundMovement(FinanceData data) async {
    final fundName = TextEditingController();
    final concept = TextEditingController();
    final amount = TextEditingController();
    String? validationMessage;

    final result = await showDialog<_FundDraft>(
      context: context,
      builder: (context) => _ControllerLifetime(
        controllers: [fundName, concept, amount],
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('Agregar dinero'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: fundName,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Aplicación o cuenta',
                      hintText: 'Ej. Mercado Pago',
                    ),
                  ),
                  const SizedBox(height: 12),
                  _amountField(amount, label: 'Cantidad agregada'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: concept,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Concepto',
                      hintText: 'Ej. Ahorro de quincena',
                    ),
                  ),
                  if (validationMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      validationMessage!,
                      style: const TextStyle(color: Color(0xFFB54747)),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () {
                  final cents = parseMoney(amount.text);
                  if (fundName.text.trim().isEmpty ||
                      concept.text.trim().isEmpty ||
                      cents == null ||
                      cents <= 0) {
                    setDialogState(
                      () => validationMessage = 'Completa la aplicación, el concepto y un monto válido.',
                    );
                    return;
                  }
                  Navigator.pop(
                    context,
                    _FundDraft(
                      name: fundName.text.trim(),
                      amount: cents,
                      concept: concept.text.trim(),
                    ),
                  );
                },
                child: const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
    if (result == null || !mounted) return;

    final existing = data.funds
        .where((fund) => fund.name.toLowerCase() == result.name.toLowerCase())
        .firstOrNull;
    final fund =
        existing ?? FundAccount(id: newId(), name: result.name, balance: 0);
    final funds = existing == null
        ? [...data.funds, fund.copyWith(balance: result.amount)]
        : data.funds
              .map(
                (item) => item.id == fund.id
                    ? item.copyWith(balance: item.balance + result.amount)
                    : item,
              )
              .toList();
    final movement = FundMovement(
      id: newId(),
      fundId: fund.id,
      amount: result.amount,
      concept: result.concept,
      date: DateTime.now(),
    );
    await _save(
      data.copyWith(
        funds: funds,
        fundMovements: [...data.fundMovements, movement],
      ),
    );
  }

  Future<bool> _confirmDeletion({
    required String title,
    required String message,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFC36A50),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<bool> _confirmAndDeleteDebt(FinanceData data, DebtAccount debt) async {
    final confirmed = await _confirmDeletion(
      title: 'Eliminar deuda',
      message:
          'Se eliminará "${debt.name}" y todo su historial de movimientos. '
          'Esta acción no se puede deshacer.',
    );
    if (!confirmed) return false;
    await _save(
      data.copyWith(
        debts: data.debts.where((item) => item.id != debt.id).toList(),
        debtMovements: data.debtMovements
            .where((item) => item.debtId != debt.id)
            .toList(),
      ),
    );
    return true;
  }

  Future<bool> _confirmAndDeleteInvestment(
    FinanceData data,
    String company,
  ) async {
    final confirmed = await _confirmDeletion(
      title: 'Eliminar inversión',
      message:
          'Se eliminará "$company" y todos sus movimientos registrados. '
          'Esta acción no se puede deshacer.',
    );
    if (!confirmed) return false;
    final normalizedCompany = company.trim().toLowerCase();
    await _save(
      data.copyWith(
        investments: data.investments
            .where(
              (item) => item.company.trim().toLowerCase() != normalizedCompany,
            )
            .toList(),
      ),
    );
    return true;
  }

  Future<bool> _confirmAndDeleteFund(FinanceData data, FundAccount fund) async {
    final confirmed = await _confirmDeletion(
      title: 'Eliminar apartado',
      message:
          'Se eliminará "${fund.name}" y todos sus movimientos registrados. '
          'Esta acción no se puede deshacer.',
    );
    if (!confirmed) return false;
    await _save(
      data.copyWith(
        funds: data.funds.where((item) => item.id != fund.id).toList(),
        fundMovements: data.fundMovements
            .where((item) => item.fundId != fund.id)
            .toList(),
      ),
    );
    return true;
  }

  Widget _loansSection(FinanceData data) {
    final loans = [...data.loans]
      ..sort((a, b) => b.loanDate.compareTo(a.loanDate));
    final summaries = {
      for (final loan in loans) loan.id: _summarizeLoan(data, loan),
    };
    final totalLent = loans.fold<int>(0, (sum, loan) => sum + loan.principal);
    final totalReceivable = summaries.values.fold<int>(
      0,
      (sum, summary) => sum + summary.remainingBalance,
    );
    final alerts = _activeLoanAlerts(data);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _summaryCard(
          label: 'Por cobrar',
          value: formatMoney(totalReceivable),
          icon: Icons.handshake_rounded,
          footnote:
              '${formatMoney(totalLent)} prestados · ${loans.length} ${loans.length == 1 ? 'préstamo' : 'préstamos'}',
        ),
        if (alerts.isNotEmpty) ...[
          const SizedBox(height: 22),
          _sectionLabel('Alertas de cobro'),
          const SizedBox(height: 10),
          ...alerts.map(
            (alert) => Card(
              color: alert.isOverdue
                  ? const Color(0xFFFFF4F0)
                  : const Color(0xFFFFFAEB),
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                onTap: () => _showLoanDetails(data, alert.loan),
                leading: _iconBox(
                  alert.isOverdue
                      ? Icons.warning_amber_rounded
                      : Icons.notifications_active_outlined,
                  alert.isOverdue
                      ? const Color(0xFFC36A50)
                      : const Color(0xFFB7791F),
                ),
                title: Text(
                  '${alert.loan.clientName} · ${alert.title}',
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  '${alert.subtitle} · Préstamo ${formatDate(alert.loan.loanDate)}',
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: _muted,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 25),
        _sectionLabel('Mis préstamos'),
        const SizedBox(height: 10),
        if (loans.isEmpty)
          _emptyCard(
            icon: Icons.handshake_outlined,
            title: 'Aún no tienes préstamos',
            detail:
                'Registra un préstamo con su porcentaje de interés, fechas de pago y moratorio.',
          )
        else
          ...loans.map(
            (loan) => _loanTile(data, loan, summaries[loan.id]!),
          ),
      ],
    );
  }

  Widget _loanTile(FinanceData data, LoanRecord loan, _LoanSummary summary) {
    final isPaid = summary.remainingBalance == 0;
    final statusColor = isPaid
        ? _green
        : summary.overdueCount > 0
        ? const Color(0xFFC36A50)
        : const Color(0xFF41677F);
    final statusText = isPaid
        ? 'Liquidado'
        : summary.overdueCount > 0
        ? 'Atrasado (${summary.overdueCount})'
        : 'Próximo pago: ${formatDate(summary.nextPaymentDate!)}';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showLoanDetails(data, loan),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 14, 8, 14),
          child: Row(
            children: [
              _iconBox(Icons.handshake_rounded, statusColor),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loan.clientName,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Prestado el ${formatDate(loan.loanDate)} · ${summary.elapsedDays} ${summary.elapsedDays == 1 ? 'día' : 'días'}',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Total: ${formatMoney(summary.totalWithAllInterest)} · Resta: ${formatMoney(summary.remainingBalance)}',
                      style: const TextStyle(color: _ink, fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Eliminar préstamo',
                onPressed: () => _confirmAndDeleteLoan(data, loan),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFC36A50),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: _muted),
              const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showLoanDetails(FinanceData data, LoanRecord loan) async {
    final currentData = _data ?? data;
    final currentLoan =
        currentData.loans.where((item) => item.id == loan.id).firstOrNull ??
        loan;
    final summary = _summarizeLoan(currentData, currentLoan);
    final payments =
        currentData.loanPayments
            .where((payment) => payment.loanId == currentLoan.id)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final clientHistory =
        currentData.loans
            .where(
              (item) =>
                  item.id != currentLoan.id &&
                  item.clientName.trim().toLowerCase() ==
                      currentLoan.clientName.trim().toLowerCase(),
            )
            .toList()
          ..sort((a, b) => b.loanDate.compareTo(a.loanDate));
    final schedule = currentLoan.paymentDates;
    final today = _dateOnly(DateTime.now());

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * .9,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentLoan.clientName,
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Préstamo del ${formatDate(currentLoan.loanDate)} · ${summary.elapsedDays} ${summary.elapsedDays == 1 ? 'día' : 'días'} transcurridos',
                            style: const TextStyle(color: _muted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Registrar pago',
                      onPressed: summary.remainingBalance <= 0
                          ? null
                          : () async {
                              Navigator.pop(sheetContext);
                              await _recordLoanPayment(
                                _data ?? currentData,
                                currentLoan,
                              );
                            },
                      icon: const Icon(
                        Icons.payments_outlined,
                        color: _green,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Eliminar préstamo',
                      onPressed: () async {
                        final deleted = await _confirmAndDeleteLoan(
                          _data ?? currentData,
                          currentLoan,
                        );
                        if (deleted && sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
                      },
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFC36A50),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cerrar detalle',
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close_rounded, color: _muted),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _loanInfoRow(
                              'Monto prestado',
                              formatMoney(currentLoan.principal),
                            ),
                            _loanInfoRow(
                              'Interés (${_formatRate(currentLoan.interestRate)}% mensual · ${_formatMonths(currentLoan.durationInMonths)})',
                              formatMoney(currentLoan.ordinaryInterest),
                            ),
                            _loanInfoRow(
                              'Total con interés',
                              formatMoney(currentLoan.totalWithInterest),
                              bold: true,
                            ),
                            _loanInfoRow(
                              'Interés moratorio total',
                              formatMoney(summary.totalLateInterest),
                              valueColor: summary.totalLateInterest > 0
                                  ? const Color(0xFFC36A50)
                                  : _ink,
                            ),
                            _loanInfoRow(
                              'Total pagado',
                              formatMoney(summary.totalPaid),
                              valueColor: _green,
                            ),
                            const Divider(height: 18),
                            _loanInfoRow(
                              'Saldo pendiente',
                              formatMoney(summary.remainingBalance),
                              bold: true,
                              valueColor: summary.remainingBalance > 0
                                  ? _ink
                                  : _green,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _sectionLabel('Interés moratorio'),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _loanInfoRow(
                              'Tasa moratoria',
                              '${_formatRate(currentLoan.lateInterestRate)}%',
                            ),
                            _loanInfoRow(
                              'Moratorio por atraso (${summary.overdueCount} venc.)',
                              formatMoney(summary.autoLateInterest),
                            ),
                            _loanInfoRow(
                              'Moratorio capturado',
                              formatMoney(currentLoan.manualLateInterest),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  Navigator.pop(sheetContext);
                                  await _editLateInterest(
                                    _data ?? currentData,
                                    currentLoan,
                                  );
                                },
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                label: const Text('Capturar moratorio'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _sectionLabel(
                      'Plan de pagos (${currentLoan.paymentCount} ${currentLoan.paymentCount == 1 ? 'pago' : 'pagos'})',
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(schedule.length, (index) {
                      final dueDate = schedule[index];
                      final installment = index == schedule.length - 1
                          ? currentLoan.totalWithInterest -
                                (currentLoan.installmentAmount *
                                    (schedule.length - 1))
                          : currentLoan.installmentAmount;
                      final cumulativeTarget = index == schedule.length - 1
                          ? currentLoan.totalWithInterest
                          : currentLoan.installmentAmount * (index + 1);
                      final covered = summary.totalPaid >= cumulativeTarget;
                      final overdue = !covered && dueDate.isBefore(today);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: _iconBox(
                            covered
                                ? Icons.check_circle_outline_rounded
                                : overdue
                                ? Icons.warning_amber_rounded
                                : Icons.event_outlined,
                            covered
                                ? _green
                                : overdue
                                ? const Color(0xFFC36A50)
                                : const Color(0xFF41677F),
                          ),
                          title: Text(
                            'Pago ${index + 1} · ${formatDate(dueDate)}',
                            style: const TextStyle(
                              color: _ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            covered
                                ? 'Cubierto'
                                : overdue
                                ? 'Vencido'
                                : 'Pendiente',
                            style: TextStyle(
                              color: covered
                                  ? _green
                                  : overdue
                                  ? const Color(0xFFC36A50)
                                  : _muted,
                            ),
                          ),
                          trailing: Text(
                            formatMoney(installment),
                            style: const TextStyle(
                              color: _ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                    _sectionLabel('Historial de pagos'),
                    const SizedBox(height: 8),
                    if (payments.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          'Todavía no hay pagos registrados para este préstamo.',
                          style: TextStyle(color: _muted),
                        ),
                      )
                    else
                      ...payments.map(
                        (payment) => _detailMovement(
                          title: payment.note.isEmpty
                              ? 'Abono recibido'
                              : payment.note,
                          subtitle: formatDateTime(payment.date),
                          amount: payment.amount,
                        ),
                      ),
                    if (clientHistory.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _sectionLabel('Otros préstamos de este cliente'),
                      const SizedBox(height: 8),
                      ...clientHistory.map((otherLoan) {
                        final otherSummary = _summarizeLoan(
                          currentData,
                          otherLoan,
                        );
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            onTap: () {
                              Navigator.pop(sheetContext);
                              _showLoanDetails(currentData, otherLoan);
                            },
                            title: Text(
                              'Préstamo del ${formatDate(otherLoan.loanDate)}',
                              style: const TextStyle(
                                color: _ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              'Prestado: ${formatMoney(otherLoan.principal)} · Interés ${_formatRate(otherLoan.interestRate)}%',
                              style: const TextStyle(color: _muted),
                            ),
                            trailing: Text(
                              otherSummary.remainingBalance == 0
                                  ? 'Liquidado'
                                  : formatMoney(otherSummary.remainingBalance),
                              style: TextStyle(
                                color: otherSummary.remainingBalance == 0
                                    ? _green
                                    : _ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loanInfoRow(
    String label,
    String value, {
    bool bold = false,
    Color valueColor = _ink,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: bold ? _ink : _muted,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addLoan(FinanceData data) async {
    final clientController = TextEditingController();
    final amountController = TextEditingController();
    final interestController = TextEditingController(text: '10');
    final lateInterestController = TextEditingController(text: '0');
    final paymentCountController = TextEditingController(text: '1');
    final loanDate = DateTime.now();
    var firstPaymentDate = DateTime(
      loanDate.year,
      loanDate.month,
      loanDate.day,
    ).add(const Duration(days: 15));
    var intervalDays = 15;
    String? validationMessage;

    final existingClients = data.loans
        .map((loan) => loan.clientName.trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    final draft = await showDialog<_LoanDraft>(
      context: context,
      builder: (dialogContext) => _ControllerLifetime(
        controllers: [
          clientController,
          amountController,
          interestController,
          lateInterestController,
          paymentCountController,
        ],
        child: StatefulBuilder(
          builder: (context, setDialogState) {
            final previewPrincipal = parseMoney(amountController.text) ?? 0;
            final previewRate =
                double.tryParse(interestController.text.replaceAll(',', '.')) ??
                0;
            final previewCount =
                int.tryParse(paymentCountController.text.trim()) ?? 1;
            final safeCount = previewCount < 1 ? 1 : previewCount;
            final previewMonths =
                safeCount *
                switch (intervalDays) {
                  7 => 0.25,
                  15 => 0.5,
                  30 => 1.0,
                  _ => intervalDays / 30.0,
                };
            final previewInterest =
                (previewPrincipal * (previewRate / 100) * previewMonths).round();
            final previewTotal = previewPrincipal + previewInterest;
            final previewInstallment = (previewTotal / safeCount).round();

            return AlertDialog(
              title: const Text('Nuevo préstamo'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Día del préstamo: ${formatDate(loanDate)} (automático)',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: clientController,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del cliente',
                      ),
                    ),
                    if (existingClients.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: existingClients
                            .take(4)
                            .map(
                              (name) => ActionChip(
                                label: Text(name),
                                onPressed: () => setDialogState(
                                  () => clientController.text = name,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setDialogState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Monto prestado',
                        prefixText: '\$ ',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: interestController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: (_) => setDialogState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Interés mensual (%)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: lateInterestController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Moratorio (%)',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: paymentCountController,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setDialogState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Cantidad de pagos',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: intervalDays,
                            decoration: const InputDecoration(
                              labelText: 'Frecuencia',
                            ),
                            items: const [
                              DropdownMenuItem(value: 7, child: Text('Semanal')),
                              DropdownMenuItem(
                                value: 15,
                                child: Text('Quincenal'),
                              ),
                              DropdownMenuItem(
                                value: 30,
                                child: Text('Mensual'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() => intervalDays = value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Día de pago: ${formatDate(firstPaymentDate)}'),
                        TextButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: firstPaymentDate,
                              firstDate: DateTime(
                                loanDate.year,
                                loanDate.month,
                                loanDate.day,
                              ),
                              lastDate: loanDate.add(
                                const Duration(days: 3650),
                              ),
                            );
                            if (picked != null) {
                              setDialogState(() => firstPaymentDate = picked);
                            }
                          },
                          child: const Text('Cambiar'),
                        ),
                      ],
                    ),
                    if (previewPrincipal > 0) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F6F8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Plazo: ${_formatMonths(previewMonths)} · Interés: ${formatMoney(previewInterest)}\n'
                          'Total con interés: ${formatMoney(previewTotal)}\n'
                          '$safeCount ${safeCount == 1 ? 'pago' : 'pagos'} de ${formatMoney(previewInstallment)}',
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    if (validationMessage != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        validationMessage!,
                        style: const TextStyle(
                          color: Color(0xFFC36A50),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () {
                    final client = clientController.text.trim();
                    final principal = parseMoney(amountController.text);
                    final rate = double.tryParse(
                      interestController.text.trim().replaceAll(',', '.'),
                    );
                    final lateRate = double.tryParse(
                      lateInterestController.text.trim().replaceAll(',', '.'),
                    );
                    final count = int.tryParse(
                      paymentCountController.text.trim(),
                    );
                    if (client.isEmpty) {
                      setDialogState(
                        () => validationMessage = 'Escribe el nombre del cliente.',
                      );
                      return;
                    }
                    if (principal == null || principal <= 0) {
                      setDialogState(
                        () => validationMessage = 'Ingresa un monto válido.',
                      );
                      return;
                    }
                    if (rate == null || rate < 0) {
                      setDialogState(
                        () => validationMessage =
                            'Ingresa un porcentaje de interés válido.',
                      );
                      return;
                    }
                    if (lateRate == null || lateRate < 0) {
                      setDialogState(
                        () => validationMessage =
                            'Ingresa un porcentaje moratorio válido.',
                      );
                      return;
                    }
                    if (count == null || count < 1) {
                      setDialogState(
                        () => validationMessage =
                            'La cantidad de pagos debe ser al menos 1.',
                      );
                      return;
                    }
                    Navigator.pop(
                      dialogContext,
                      _LoanDraft(
                        clientName: client,
                        principal: principal,
                        interestRate: rate,
                        lateInterestRate: lateRate,
                        loanDate: loanDate,
                        firstPaymentDate: firstPaymentDate,
                        paymentCount: count,
                        paymentIntervalDays: intervalDays,
                      ),
                    );
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        ),
      ),
    );
    if (draft == null) return;

    final loan = LoanRecord(
      id: newId(),
      clientName: draft.clientName,
      principal: draft.principal,
      interestRate: draft.interestRate,
      lateInterestRate: draft.lateInterestRate,
      loanDate: draft.loanDate,
      firstPaymentDate: draft.firstPaymentDate,
      paymentCount: draft.paymentCount,
      paymentIntervalDays: draft.paymentIntervalDays,
    );
    await _save(data.copyWith(loans: [...data.loans, loan]));
  }

  Future<void> _recordLoanPayment(FinanceData data, LoanRecord loan) async {
    final summary = _summarizeLoan(data, loan);
    final amountController = TextEditingController(
      text: (summary.remainingBalance / 100).toStringAsFixed(2),
    );
    final noteController = TextEditingController();
    String? validationMessage;

    final result = await showDialog<(int, String)>(
      context: context,
      builder: (dialogContext) => _ControllerLifetime(
        controllers: [amountController, noteController],
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text('Registrar pago · ${loan.clientName}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Saldo pendiente: ${formatMoney(summary.remainingBalance)}',
                  style: const TextStyle(color: _muted, fontSize: 13),
                ),
                const SizedBox(height: 12),
                _amountField(amountController, label: 'Monto del pago'),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nota o concepto (opcional)',
                  ),
                ),
                if (validationMessage != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    validationMessage!,
                    style: const TextStyle(
                      color: Color(0xFFC36A50),
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () {
                  final parsed = parseMoney(amountController.text);
                  if (parsed == null || parsed <= 0) {
                    setDialogState(
                      () => validationMessage = 'Ingresa un monto válido.',
                    );
                    return;
                  }
                  if (parsed > summary.remainingBalance) {
                    setDialogState(
                      () => validationMessage =
                          'El pago no puede superar el saldo pendiente.',
                    );
                    return;
                  }
                  Navigator.pop(
                    dialogContext,
                    (parsed, noteController.text.trim()),
                  );
                },
                child: const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
    if (result == null) return;

    final payment = LoanPayment(
      id: newId(),
      loanId: loan.id,
      amount: result.$1,
      date: DateTime.now(),
      note: result.$2,
    );
    await _save(
      data.copyWith(loanPayments: [...data.loanPayments, payment]),
    );
  }

  Future<void> _editLateInterest(FinanceData data, LoanRecord loan) async {
    final rateController = TextEditingController(
      text: _formatRate(loan.lateInterestRate),
    );
    final manualController = TextEditingController(
      text: (loan.manualLateInterest / 100).toStringAsFixed(2),
    );
    String? validationMessage;

    final result = await showDialog<(double, int)>(
      context: context,
      builder: (dialogContext) => _ControllerLifetime(
        controllers: [rateController, manualController],
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('Capturar interés moratorio'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: rateController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Tasa moratoria (%)',
                  ),
                ),
                const SizedBox(height: 12),
                _amountField(
                  manualController,
                  label: 'Moratorio adicional capturado',
                ),
                if (validationMessage != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    validationMessage!,
                    style: const TextStyle(
                      color: Color(0xFFC36A50),
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () {
                  final rate = double.tryParse(
                    rateController.text.trim().replaceAll(',', '.'),
                  );
                  final manual = parseMoney(manualController.text);
                  if (rate == null || rate < 0) {
                    setDialogState(
                      () => validationMessage = 'Ingresa una tasa válida.',
                    );
                    return;
                  }
                  if (manual == null || manual < 0) {
                    setDialogState(
                      () => validationMessage = 'Ingresa un monto válido.',
                    );
                    return;
                  }
                  Navigator.pop(dialogContext, (rate, manual));
                },
                child: const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
    if (result == null) return;

    final updatedLoans = data.loans
        .map(
          (item) => item.id == loan.id
              ? item.copyWith(
                  lateInterestRate: result.$1,
                  manualLateInterest: result.$2,
                )
              : item,
        )
        .toList();
    await _save(data.copyWith(loans: updatedLoans));
  }

  Future<bool> _confirmAndDeleteLoan(FinanceData data, LoanRecord loan) async {
    final confirmed = await _confirmDeletion(
      title: 'Eliminar préstamo',
      message:
          'Se eliminará el préstamo de "${loan.clientName}" del ${formatDate(loan.loanDate)} y su historial de pagos. '
          'Esta acción no se puede deshacer.',
    );
    if (!confirmed) return false;
    await _save(
      data.copyWith(
        loans: data.loans.where((item) => item.id != loan.id).toList(),
        loanPayments: data.loanPayments
            .where((item) => item.loanId != loan.id)
            .toList(),
      ),
    );
    return true;
  }

  _LoanSummary _summarizeLoan(FinanceData data, LoanRecord loan) {
    final totalPaid = data.loanPayments
        .where((payment) => payment.loanId == loan.id)
        .fold<int>(0, (sum, payment) => sum + payment.amount);
    final schedule = loan.paymentDates;
    final today = _dateOnly(DateTime.now());
    final loanDay = _dateOnly(loan.loanDate);
    final elapsedDays = today.difference(loanDay).inDays < 0
        ? 0
        : today.difference(loanDay).inDays;

    var overdueCount = 0;
    DateTime? nextPaymentDate;
    for (var i = 0; i < schedule.length; i++) {
      final cumulativeTarget = i == schedule.length - 1
          ? loan.totalWithInterest
          : loan.installmentAmount * (i + 1);
      final covered = totalPaid >= cumulativeTarget;
      if (!covered) {
        nextPaymentDate ??= schedule[i];
        if (schedule[i].isBefore(today)) {
          overdueCount++;
        }
      }
    }

    final autoLateInterest = overdueCount > 0 && loan.lateInterestRate > 0
        ? (loan.installmentAmount * (loan.lateInterestRate / 100) * overdueCount)
              .round()
        : 0;
    final totalLateInterest = autoLateInterest + loan.manualLateInterest;
    final totalWithAllInterest = loan.totalWithInterest + totalLateInterest;
    final remaining = totalWithAllInterest - totalPaid;

    return _LoanSummary(
      totalPaid: totalPaid,
      autoLateInterest: autoLateInterest,
      totalLateInterest: totalLateInterest,
      totalWithAllInterest: totalWithAllInterest,
      remainingBalance: remaining < 0 ? 0 : remaining,
      overdueCount: overdueCount,
      nextPaymentDate: nextPaymentDate,
      elapsedDays: elapsedDays,
    );
  }

  List<_LoanAlert> _activeLoanAlerts(FinanceData data) {
    final today = _dateOnly(DateTime.now());
    final alerts = <_LoanAlert>[];
    for (final loan in data.loans) {
      final summary = _summarizeLoan(data, loan);
      final nextDate = summary.nextPaymentDate;
      if (summary.remainingBalance <= 0 || nextDate == null) continue;
      final daysDiff = nextDate.difference(today).inDays;
      if (daysDiff < 0) {
        alerts.add(
          _LoanAlert(
            loan: loan,
            title: 'Pago vencido',
            subtitle:
                'Venció el ${formatDate(nextDate)} · Cuota ${formatMoney(loan.installmentAmount)}',
            isOverdue: true,
          ),
        );
      } else if (daysDiff == 0) {
        alerts.add(
          _LoanAlert(
            loan: loan,
            title: 'Cobrar hoy',
            subtitle:
                'Fecha de pago hoy · Cuota ${formatMoney(loan.installmentAmount)}',
            isOverdue: false,
          ),
        );
      } else if (daysDiff <= 3) {
        alerts.add(
          _LoanAlert(
            loan: loan,
            title: 'Próximo cobro',
            subtitle:
                'Vence en $daysDiff ${daysDiff == 1 ? 'día' : 'días'} (${formatDate(nextDate)})',
            isOverdue: false,
          ),
        );
      }
    }
    return alerts;
  }

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  String _formatRate(double rate) {
    if (rate == rate.roundToDouble()) return rate.toStringAsFixed(0);
    return rate.toStringAsFixed(2);
  }

  String _formatMonths(double months) {
    final formatted = months == months.roundToDouble()
        ? months.toStringAsFixed(0)
        : months.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    return '$formatted ${months == 1 ? 'mes' : 'meses'}';
  }

  double _netSharesForCompany(
    List<InvestmentMovement> movements,
    String company,
  ) {
    return movements
        .where(
          (movement) =>
              movement.company.trim().toLowerCase() ==
              company.trim().toLowerCase(),
        )
        .fold<double>(
          0,
          (shares, movement) =>
              shares +
              (movement.type == InvestmentType.buy ? 1 : -1) *
                  movement.amount /
                  movement.sharePrice,
        );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _LoanSummary {
  const _LoanSummary({
    required this.totalPaid,
    required this.autoLateInterest,
    required this.totalLateInterest,
    required this.totalWithAllInterest,
    required this.remainingBalance,
    required this.overdueCount,
    required this.nextPaymentDate,
    required this.elapsedDays,
  });

  final int totalPaid;
  final int autoLateInterest;
  final int totalLateInterest;
  final int totalWithAllInterest;
  final int remainingBalance;
  final int overdueCount;
  final DateTime? nextPaymentDate;
  final int elapsedDays;
}

class _LoanAlert {
  const _LoanAlert({
    required this.loan,
    required this.title,
    required this.subtitle,
    required this.isOverdue,
  });

  final LoanRecord loan;
  final String title;
  final String subtitle;
  final bool isOverdue;
}

class _LoanDraft {
  const _LoanDraft({
    required this.clientName,
    required this.principal,
    required this.interestRate,
    required this.lateInterestRate,
    required this.loanDate,
    required this.firstPaymentDate,
    required this.paymentCount,
    required this.paymentIntervalDays,
  });

  final String clientName;
  final int principal;
  final double interestRate;
  final double lateInterestRate;
  final DateTime loanDate;
  final DateTime firstPaymentDate;
  final int paymentCount;
  final int paymentIntervalDays;
}

class _DebtChangeDraft {
  const _DebtChangeDraft({
    required this.amount,
    required this.isPayment,
    required this.fund,
  });

  final int amount;
  final bool isPayment;
  final FundAccount? fund;
}

class _FundDraft {
  const _FundDraft({
    required this.name,
    required this.amount,
    required this.concept,
  });

  final String name;
  final int amount;
  final String concept;
}

class _ControllerLifetime extends StatefulWidget {
  const _ControllerLifetime({required this.controllers, required this.child});

  final List<TextEditingController> controllers;
  final Widget child;

  @override
  State<_ControllerLifetime> createState() => _ControllerLifetimeState();
}

class _ControllerLifetimeState extends State<_ControllerLifetime> {
  @override
  Widget build(BuildContext context) => widget.child;

  @override
  void dispose() {
    for (final controller in widget.controllers) {
      controller.dispose();
    }
    super.dispose();
  }
}

Widget _amountField(TextEditingController controller, {required String label}) {
  return TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: label, prefixText: '\$ '),
  );
}

int? parseMoney(String text) {
  var normalized = text.trim().replaceAll(RegExp(r'[\s$]'), '');
  if (normalized.contains(',') && normalized.contains('.')) {
    normalized = normalized.replaceAll(',', '');
  } else if (normalized.contains(',')) {
    final thousandsSeparated = RegExp(r'^\d{1,3}(,\d{3})+$');
    normalized = thousandsSeparated.hasMatch(normalized)
        ? normalized.replaceAll(',', '')
        : normalized.replaceAll(',', '.');
  }
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(normalized)) return null;
  final value = double.tryParse(normalized);
  if (value == null || !value.isFinite || value < 0) return null;
  return (value * 100).round();
}

String formatMoney(int cents) {
  final value = (cents.abs() / 100).toStringAsFixed(2);
  final parts = value.split('.');
  final grouped = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
  return '${cents < 0 ? '-\$' : '\$'}$grouped.${parts.last}';
}

String formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

String formatDateTime(DateTime date) =>
    '${formatDate(date)} · ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
