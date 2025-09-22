class DateUtilsExt {
  static int daysLeft(DateTime expireAt) => expireAt.difference(DateTime.now()).inDays;
  static String phaseColorClass(DateTime expireAt, DateTime addedAt){
    final total = expireAt.difference(addedAt).inDays;
    final left = daysLeft(expireAt);
    if(left<0) return 'expired';
    if(left <= 7) return 'urgent';
    if(left <= total/2) return 'near';
    return 'safe';
  }
}
