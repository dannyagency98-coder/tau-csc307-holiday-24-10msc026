enum Account {
  bank('Bank', 'Money in your bank account'),
  cash('Cash', 'Notes in your pocket'),
  mobile('Mobile', 'Money in a mobile wallet');

  const Account(this.label, this.description);

  factory Account.fromName(String? name) {
    return values.asNameMap()[name] ?? Account.bank;
  }

  final String label;
  final String description;
}
