// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coin.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Coin _$CoinFromJson(Map<String, dynamic> json) => Coin(
  symbol: json['symbol'] as String,
  name: json['name'] as String,
  currentPrice: (json['currentPrice'] as num).toDouble(),
  status: json['status'] as String,
  lastUpdated: DateTime.parse(json['lastUpdated'] as String),
);

Map<String, dynamic> _$CoinToJson(Coin instance) => <String, dynamic>{
  'symbol': instance.symbol,
  'name': instance.name,
  'currentPrice': instance.currentPrice,
  'status': instance.status,
  'lastUpdated': instance.lastUpdated.toIso8601String(),
};
