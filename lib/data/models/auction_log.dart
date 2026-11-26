enum AuctionActionType {
  sold('Sold'),
  unsold('Unsold'),
  returnedToPool('Returned to Pool');

  const AuctionActionType(this.label);
  final String label;

  static AuctionActionType fromName(String value) {
    return AuctionActionType.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => AuctionActionType.sold,
    );
  }
}

class AuctionLog {
  const AuctionLog({
    required this.id,
    required this.playerId,
    required this.playerName,
    required this.action,
    required this.amount,
    required this.timestamp,
    this.teamId,
    this.teamName,
    this.note,
  });

  final String id;
  final String playerId;
  final String playerName;
  final String? teamId;
  final String? teamName;
  final AuctionActionType action;
  final int amount;
  final DateTime timestamp;
  final String? note;

  Map<String, dynamic> toJson() => {
        'id': id,
        'playerId': playerId,
        'playerName': playerName,
        'teamId': teamId,
        'teamName': teamName,
        'action': action.name,
        'amount': amount,
        'timestamp': timestamp.toIso8601String(),
        'note': note,
      };

  factory AuctionLog.fromJson(Map<String, dynamic> json) => AuctionLog(
        id: json['id'] as String,
        playerId: json['playerId'] as String,
        playerName: json['playerName'] as String,
        teamId: json['teamId'] as String?,
        teamName: json['teamName'] as String?,
        action: AuctionActionType.fromName(json['action'] as String),
        amount: json['amount'] as int,
        timestamp: DateTime.parse(json['timestamp'] as String),
        note: json['note'] as String?,
      );
}
