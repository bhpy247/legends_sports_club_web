import 'package:flutter/material.dart';

class AuctionTeam {
  const AuctionTeam({
    required this.id,
    required this.name,
    required this.shortName,
    required this.ownerName,
    required this.ownerPhone,
    required this.colorValue,
    required this.totalPurse,
    required this.tagline,
    this.captainName,
  });

  final String id;
  final String name;
  final String shortName;
  final String ownerName;
  final String ownerPhone;
  final int colorValue;
  final int totalPurse;
  final String tagline;
  final String? captainName;

  Color get color => Color(colorValue);

  AuctionTeam copyWith({
    String? id,
    String? name,
    String? shortName,
    String? ownerName,
    String? ownerPhone,
    int? colorValue,
    int? totalPurse,
    String? tagline,
    String? captainName,
  }) {
    return AuctionTeam(
      id: id ?? this.id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      ownerName: ownerName ?? this.ownerName,
      ownerPhone: ownerPhone ?? this.ownerPhone,
      colorValue: colorValue ?? this.colorValue,
      totalPurse: totalPurse ?? this.totalPurse,
      tagline: tagline ?? this.tagline,
      captainName: captainName ?? this.captainName,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'shortName': shortName,
        'ownerName': ownerName,
        'ownerPhone': ownerPhone,
        'colorValue': colorValue,
        'totalPurse': totalPurse,
        'tagline': tagline,
        'captainName': captainName,
      };

  factory AuctionTeam.fromJson(Map<String, dynamic> json) => AuctionTeam(
        id: json['id'] as String,
        name: json['name'] as String,
        shortName: json['shortName'] as String,
        ownerName: json['ownerName'] as String,
        ownerPhone: json['ownerPhone'] as String,
        colorValue: json['colorValue'] as int,
        totalPurse: json['totalPurse'] as int,
        tagline: json['tagline'] as String,
        captainName: json['captainName'] as String?,
      );
}
