class TradeProfile {
  const TradeProfile({this.companyName = '', this.abn = '', this.refrigerationLicence = '', this.workshopAddress = ''});
  final String companyName;
  final String abn;
  final String refrigerationLicence;
  final String workshopAddress;
  int get completedFields => [companyName, abn, refrigerationLicence, workshopAddress].where((value) => value.trim().isNotEmpty).length;
  bool get isComplete => completedFields == 4;
}
