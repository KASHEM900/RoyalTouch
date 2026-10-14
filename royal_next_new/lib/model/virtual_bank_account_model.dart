class VirtualBankAccount {
  const VirtualBankAccount({
    required this.accountHolderName,
    required this.accountNumber,
    required this.bankName,
    required this.branch,
    required this.routingNo,
    required this.isConfigured,
    required this.isActive,
    required this.status,
  });

  final String accountHolderName;
  final String accountNumber;
  final String bankName;
  final String branch;
  final String routingNo;
  final bool isConfigured;
  final bool? isActive;
  final String status;

  factory VirtualBankAccount.fromJson(Map<String, dynamic> json) {
    return VirtualBankAccount(
      accountHolderName: json['accountHolderName']?.toString() ?? '',
      accountNumber: json['accountNumber']?.toString() ?? '',
      bankName: json['bankName']?.toString() ?? '',
      branch: json['branch']?.toString() ?? '',
      routingNo: json['routingNo']?.toString() ?? '',
      isConfigured: json['isConfigured'] == true,
      isActive: json['isActive'] is bool ? json['isActive'] as bool : null,
      status: json['status']?.toString() ?? '',
    );
  }
}

class AccountDetailsResponse {
  const AccountDetailsResponse({
    required this.success,
    required this.clientCode,
    required this.banks,
  });

  final bool success;
  final String clientCode;
  final List<VirtualBankAccount> banks;

  factory AccountDetailsResponse.fromJson(Map<String, dynamic> json) {
    final rawBanks = json['banks'];
    if (rawBanks is! List) {
      throw const FormatException('Account details response has no bank list.');
    }

    return AccountDetailsResponse(
      success: json['success'] == true,
      clientCode: json['clientCode']?.toString() ?? '',
      banks: rawBanks
          .whereType<Map<String, dynamic>>()
          .map(VirtualBankAccount.fromJson)
          .toList(growable: false),
    );
  }
}
