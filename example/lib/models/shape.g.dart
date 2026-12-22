// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shape.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Circle _$CircleFromJson(Map<String, dynamic> json) => Circle(
  id: (json['id'] as num).toInt(),
  radius: (json['radius'] as num).toInt(),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$CircleToJson(Circle instance) => <String, dynamic>{
  'id': instance.id,
  'radius': instance.radius,
  'runtimeType': instance.$type,
};

_Square _$SquareFromJson(Map<String, dynamic> json) => _Square(
  id: (json['id'] as num).toInt(),
  side: (json['side'] as num).toInt(),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$SquareToJson(_Square instance) => <String, dynamic>{
  'id': instance.id,
  'side': instance.side,
  'runtimeType': instance.$type,
};
