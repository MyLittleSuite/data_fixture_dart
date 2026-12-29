// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Click _$ClickFromJson(Map<String, dynamic> json) => Click(
  x: (json['x'] as num).toInt(),
  y: (json['y'] as num).toInt(),
  $type: json['kind'] as String?,
);

Map<String, dynamic> _$ClickToJson(Click instance) => <String, dynamic>{
  'x': instance.x,
  'y': instance.y,
  'kind': instance.$type,
};

_Scroll _$ScrollFromJson(Map<String, dynamic> json) => _Scroll(
  offset: (json['offset'] as num).toInt(),
  $type: json['kind'] as String?,
);

Map<String, dynamic> _$ScrollToJson(_Scroll instance) => <String, dynamic>{
  'offset': instance.offset,
  'kind': instance.$type,
};

Close _$CloseFromJson(Map<String, dynamic> json) =>
    Close($type: json['kind'] as String?);

Map<String, dynamic> _$CloseToJson(Close instance) => <String, dynamic>{
  'kind': instance.$type,
};
