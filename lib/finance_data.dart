import 'dart:math';

enum InvestmentType { buy, sell }

String newId() =>
    '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}';

class DebtAccount {
  const DebtAccount({
    required this.id,
    required this.name,
    required this.balance,
  });

  final String id;
  final String name;
  final int balance;

  DebtAccount copyWith({int? balance}) =>
      DebtAccount(id: id, name: name, balance: balance ?? this.balance);

  Map<String, Object> toJson() => {'id': id, 'name': name, 'balance': balance};

  factory DebtAccount.fromJson(Map<String, dynamic> json) => DebtAccount(
    id: json['id'] as String,
    name: json['name'] as String,
    balance: json['balance'] as int,
  );
}

class DebtMovement {
  const DebtMovement({
    required this.id,
    required this.debtId,
    required this.amount,
    required this.concept,
    required this.date,
    this.fundMovementId,
  });

  final String id;
  final String debtId;
  final int amount;
  final String concept;
  final DateTime date;
  final String? fundMovementId;

  Map<String, Object?> toJson() => {
    'id': id,
    'debtId': debtId,
    'amount': amount,
    'concept': concept,
    'date': date.toIso8601String(),
    'fundMovementId': fundMovementId,
  };

  factory DebtMovement.fromJson(Map<String, dynamic> json) => DebtMovement(
    id: json['id'] as String,
    debtId: json['debtId'] as String,
    amount: json['amount'] as int,
    concept: json['concept'] as String,
    date: DateTime.parse(json['date'] as String),
    fundMovementId: json['fundMovementId'] as String?,
  );
}

class FundAccount {
  const FundAccount({
    required this.id,
    required this.name,
    required this.balance,
    this.annualInterestRate = 0,
    this.lastInterestDate,
  });

  final String id;
  final String name;
  final int balance;
  final double annualInterestRate;
  final DateTime? lastInterestDate;

  FundAccount copyWith({
    int? balance,
    double? annualInterestRate,
    DateTime? lastInterestDate,
  }) => FundAccount(
    id: id,
    name: name,
    balance: balance ?? this.balance,
    annualInterestRate: annualInterestRate ?? this.annualInterestRate,
    lastInterestDate: lastInterestDate ?? this.lastInterestDate,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'balance': balance,
    'annualInterestRate': annualInterestRate,
    'lastInterestDate': lastInterestDate?.toIso8601String(),
  };

  factory FundAccount.fromJson(Map<String, dynamic> json) => FundAccount(
    id: json['id'] as String,
    name: json['name'] as String,
    balance: json['balance'] as int,
    annualInterestRate: (json['annualInterestRate'] as num?)?.toDouble() ?? 0,
    lastInterestDate: json['lastInterestDate'] != null
        ? DateTime.parse(json['lastInterestDate'] as String)
        : null,
  );
}

class FundMovement {
  const FundMovement({
    required this.id,
    required this.fundId,
    required this.amount,
    required this.concept,
    required this.date,
    this.debtMovementId,
  });

  final String id;
  final String fundId;
  final int amount;
  final String concept;
  final DateTime date;
  final String? debtMovementId;

  Map<String, Object?> toJson() => {
    'id': id,
    'fundId': fundId,
    'amount': amount,
    'concept': concept,
    'date': date.toIso8601String(),
    'debtMovementId': debtMovementId,
  };

  factory FundMovement.fromJson(Map<String, dynamic> json) => FundMovement(
    id: json['id'] as String,
    fundId: json['fundId'] as String,
    amount: json['amount'] as int,
    concept: json['concept'] as String,
    date: DateTime.parse(json['date'] as String),
    debtMovementId: json['debtMovementId'] as String?,
  );
}

class InvestmentMovement {
  const InvestmentMovement({
    required this.id,
    required this.type,
    required this.company,
    required this.amount,
    required this.sharePrice,
    required this.date,
  });

  final String id;
  final InvestmentType type;
  final String company;
  final int amount;
  final int sharePrice;
  final DateTime date;

  Map<String, Object> toJson() => {
    'id': id,
    'type': type.name,
    'company': company,
    'amount': amount,
    'sharePrice': sharePrice,
    'date': date.toIso8601String(),
  };

  factory InvestmentMovement.fromJson(Map<String, dynamic> json) =>
      InvestmentMovement(
        id: json['id'] as String,
        type: InvestmentType.values.byName(json['type'] as String),
        company: json['company'] as String,
        amount: json['amount'] as int,
        sharePrice: json['sharePrice'] as int,
        date: DateTime.parse(json['date'] as String),
      );
}

class LoanRecord {
  const LoanRecord({
    required this.id,
    required this.clientName,
    required this.principal,
    required this.interestRate,
    required this.lateInterestRate,
    required this.loanDate,
    required this.firstPaymentDate,
    required this.paymentCount,
    required this.paymentIntervalDays,
    this.manualLateInterest = 0,
  });

  final String id;
  final String clientName;
  final int principal;
  final double interestRate;
  final double lateInterestRate;
  final DateTime loanDate;
  final DateTime firstPaymentDate;
  final int paymentCount;
  final int paymentIntervalDays;
  final int manualLateInterest;

  double get durationInMonths {
    final count = paymentCount < 1 ? 1 : paymentCount;
    final monthsPerPeriod = switch (paymentIntervalDays) {
      7 => 0.25,
      15 => 0.5,
      30 => 1.0,
      _ => paymentIntervalDays / 30.0,
    };
    return count * monthsPerPeriod;
  }

  int get ordinaryInterest =>
      (principal * (interestRate / 100) * durationInMonths).round();

  int get totalWithInterest => principal + ordinaryInterest;

  int get installmentAmount {
    final count = paymentCount < 1 ? 1 : paymentCount;
    return (totalWithInterest / count).round();
  }

  List<DateTime> get paymentDates {
    final count = paymentCount < 1 ? 1 : paymentCount;
    final interval = paymentIntervalDays < 1 ? 15 : paymentIntervalDays;
    final base = DateTime(
      firstPaymentDate.year,
      firstPaymentDate.month,
      firstPaymentDate.day,
    );
    return List.generate(
      count,
      (index) => base.add(Duration(days: interval * index)),
    );
  }

  LoanRecord copyWith({
    double? lateInterestRate,
    int? manualLateInterest,
  }) => LoanRecord(
    id: id,
    clientName: clientName,
    principal: principal,
    interestRate: interestRate,
    lateInterestRate: lateInterestRate ?? this.lateInterestRate,
    loanDate: loanDate,
    firstPaymentDate: firstPaymentDate,
    paymentCount: paymentCount,
    paymentIntervalDays: paymentIntervalDays,
    manualLateInterest: manualLateInterest ?? this.manualLateInterest,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'clientName': clientName,
    'principal': principal,
    'interestRate': interestRate,
    'lateInterestRate': lateInterestRate,
    'loanDate': loanDate.toIso8601String(),
    'firstPaymentDate': firstPaymentDate.toIso8601String(),
    'paymentCount': paymentCount,
    'paymentIntervalDays': paymentIntervalDays,
    'manualLateInterest': manualLateInterest,
  };

  factory LoanRecord.fromJson(Map<String, dynamic> json) => LoanRecord(
    id: json['id'] as String,
    clientName: json['clientName'] as String,
    principal: json['principal'] as int,
    interestRate: (json['interestRate'] as num).toDouble(),
    lateInterestRate: (json['lateInterestRate'] as num?)?.toDouble() ?? 0,
    loanDate: DateTime.parse(json['loanDate'] as String),
    firstPaymentDate: DateTime.parse(json['firstPaymentDate'] as String),
    paymentCount: (json['paymentCount'] as int?) ?? 1,
    paymentIntervalDays: (json['paymentIntervalDays'] as int?) ?? 15,
    manualLateInterest: (json['manualLateInterest'] as int?) ?? 0,
  );
}

class LoanPayment {
  const LoanPayment({
    required this.id,
    required this.loanId,
    required this.amount,
    required this.date,
    this.note = '',
  });

  final String id;
  final String loanId;
  final int amount;
  final DateTime date;
  final String note;

  Map<String, Object> toJson() => {
    'id': id,
    'loanId': loanId,
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
  };

  factory LoanPayment.fromJson(Map<String, dynamic> json) => LoanPayment(
    id: json['id'] as String,
    loanId: json['loanId'] as String,
    amount: json['amount'] as int,
    date: DateTime.parse(json['date'] as String),
    note: (json['note'] as String?) ?? '',
  );
}

class FinanceData {
  const FinanceData({
    this.debts = const [],
    this.debtMovements = const [],
    this.funds = const [],
    this.fundMovements = const [],
    this.investments = const [],
    this.loans = const [],
    this.loanPayments = const [],
  });

  final List<DebtAccount> debts;
  final List<DebtMovement> debtMovements;
  final List<FundAccount> funds;
  final List<FundMovement> fundMovements;
  final List<InvestmentMovement> investments;
  final List<LoanRecord> loans;
  final List<LoanPayment> loanPayments;

  FinanceData copyWith({
    List<DebtAccount>? debts,
    List<DebtMovement>? debtMovements,
    List<FundAccount>? funds,
    List<FundMovement>? fundMovements,
    List<InvestmentMovement>? investments,
    List<LoanRecord>? loans,
    List<LoanPayment>? loanPayments,
  }) => FinanceData(
    debts: debts ?? this.debts,
    debtMovements: debtMovements ?? this.debtMovements,
    funds: funds ?? this.funds,
    fundMovements: fundMovements ?? this.fundMovements,
    investments: investments ?? this.investments,
    loans: loans ?? this.loans,
    loanPayments: loanPayments ?? this.loanPayments,
  );

  Map<String, Object> toJson() => {
    'debts': debts.map((item) => item.toJson()).toList(),
    'debtMovements': debtMovements.map((item) => item.toJson()).toList(),
    'funds': funds.map((item) => item.toJson()).toList(),
    'fundMovements': fundMovements.map((item) => item.toJson()).toList(),
    'investments': investments.map((item) => item.toJson()).toList(),
    'loans': loans.map((item) => item.toJson()).toList(),
    'loanPayments': loanPayments.map((item) => item.toJson()).toList(),
  };

  factory FinanceData.fromJson(Map<String, dynamic> json) {
    final debts = _readList(json, 'debts', DebtAccount.fromJson);
    final debtMovements = _readList(
      json,
      'debtMovements',
      DebtMovement.fromJson,
    );
    final funds = _readList(json, 'funds', FundAccount.fromJson);
    final fundMovements = _readList(
      json,
      'fundMovements',
      FundMovement.fromJson,
    );
    return _linkLegacyDebtPayments(
      debts: debts,
      debtMovements: debtMovements,
      funds: funds,
      fundMovements: fundMovements,
      investments: _readList(json, 'investments', InvestmentMovement.fromJson),
      loans: _readList(json, 'loans', LoanRecord.fromJson),
      loanPayments: _readList(json, 'loanPayments', LoanPayment.fromJson),
    );
  }

  static FinanceData _linkLegacyDebtPayments({
    required List<DebtAccount> debts,
    required List<DebtMovement> debtMovements,
    required List<FundAccount> funds,
    required List<FundMovement> fundMovements,
    required List<InvestmentMovement> investments,
    required List<LoanRecord> loans,
    required List<LoanPayment> loanPayments,
  }) {
    final linkedDebtMovements = [...debtMovements];
    final linkedFundMovements = [...fundMovements];
    for (var index = 0; index < linkedDebtMovements.length; index++) {
      final debtMovement = linkedDebtMovements[index];
      if (debtMovement.amount >= 0 || debtMovement.fundMovementId != null) {
        continue;
      }
      final debt = debts
          .where((item) => item.id == debtMovement.debtId)
          .firstOrNull;
      const sourcePrefix = 'Pago desde ';
      if (debt == null || !debtMovement.concept.startsWith(sourcePrefix)) {
        continue;
      }
      final fundName = debtMovement.concept.substring(sourcePrefix.length);
      final candidates = <int>[];
      for (
        var fundMovementIndex = 0;
        fundMovementIndex < linkedFundMovements.length;
        fundMovementIndex++
      ) {
        final fundMovement = linkedFundMovements[fundMovementIndex];
        final fund = funds
            .where((item) => item.id == fundMovement.fundId)
            .firstOrNull;
        if (fundMovement.debtMovementId == null &&
            fund != null &&
            fund.name.toLowerCase() == fundName.toLowerCase() &&
            fundMovement.amount == debtMovement.amount &&
            fundMovement.concept == 'Pago a ${debt.name}' &&
            (fundMovement.date.difference(debtMovement.date).inMilliseconds)
                    .abs() <
                60000) {
          candidates.add(fundMovementIndex);
        }
      }
      if (candidates.length != 1) continue;
      final fundMovementIndex = candidates.single;
      final fundMovement = linkedFundMovements[fundMovementIndex];
      linkedDebtMovements[index] = DebtMovement(
        id: debtMovement.id,
        debtId: debtMovement.debtId,
        amount: debtMovement.amount,
        concept: debtMovement.concept,
        date: debtMovement.date,
        fundMovementId: fundMovement.id,
      );
      linkedFundMovements[fundMovementIndex] = FundMovement(
        id: fundMovement.id,
        fundId: fundMovement.fundId,
        amount: fundMovement.amount,
        concept: fundMovement.concept,
        date: fundMovement.date,
        debtMovementId: debtMovement.id,
      );
    }
    return FinanceData(
      debts: debts,
      debtMovements: linkedDebtMovements,
      funds: funds,
      fundMovements: linkedFundMovements,
      investments: investments,
      loans: loans,
      loanPayments: loanPayments,
    );
  }

  (FinanceData data, bool changed) applyDailyFundInterest({DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    var changed = false;
    final updatedFunds = <FundAccount>[];
    final generatedMovements = <FundMovement>[];

    for (final fund in funds) {
      if (fund.annualInterestRate <= 0) {
        updatedFunds.add(fund);
        continue;
      }
      final lastDate = fund.lastInterestDate == null
          ? null
          : DateTime(
              fund.lastInterestDate!.year,
              fund.lastInterestDate!.month,
              fund.lastInterestDate!.day,
            );
      if (lastDate == null) {
        changed = true;
        updatedFunds.add(fund.copyWith(lastInterestDate: today));
        continue;
      }
      if (!today.isAfter(lastDate)) {
        updatedFunds.add(fund);
        continue;
      }

      final days = today.difference(lastDate).inDays;
      var runningBalance = fund.balance;
      final rateLabel =
          fund.annualInterestRate == fund.annualInterestRate.roundToDouble()
          ? fund.annualInterestRate.toStringAsFixed(0)
          : fund.annualInterestRate
                .toStringAsFixed(2)
                .replaceFirst(RegExp(r'\.?0+$'), '');

      for (var day = 1; day <= days; day++) {
        if (runningBalance <= 0) break;
        final dailyInterest =
            (runningBalance * (fund.annualInterestRate / 100) / 360).floor();
        if (dailyInterest > 0) {
          runningBalance += dailyInterest;
          generatedMovements.add(
            FundMovement(
              id: newId(),
              fundId: fund.id,
              amount: dailyInterest,
              concept: 'Rendimiento diario ($rateLabel% anual)',
              date: lastDate.add(Duration(days: day)),
            ),
          );
        }
      }
      changed = true;
      updatedFunds.add(
        fund.copyWith(balance: runningBalance, lastInterestDate: today),
      );
    }

    if (!changed) return (this, false);
    return (
      copyWith(
        funds: updatedFunds,
        fundMovements: [...fundMovements, ...generatedMovements],
      ),
      true,
    );
  }

  static List<T> _readList<T>(
    Map<String, dynamic> json,
    String key,
    T Function(Map<String, dynamic>) decode,
  ) {
    final values = json[key] as List<dynamic>? ?? const [];
    return values
        .map((value) => decode(value as Map<String, dynamic>))
        .toList();
  }
}
