// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
Event _$EventFromJson(
  Map<String, dynamic> json
) {
        switch (json['kind']) {
                  case 'click':
          return Click.fromJson(
            json
          );
                case 'scroll':
          return _Scroll.fromJson(
            json
          );
                case 'close':
          return Close.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'kind',
  'Event',
  'Invalid union type "${json['kind']}"!'
);
        }
      
}

/// @nodoc
mixin _$Event {



  /// Serializes this Event to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Event);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Event()';
}


}

/// @nodoc
class $EventCopyWith<$Res>  {
$EventCopyWith(Event _, $Res Function(Event) __);
}


/// Adds pattern-matching-related methods to [Event].
extension EventPatterns on Event {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Click value)?  click,TResult Function( _Scroll value)?  scroll,TResult Function( Close value)?  close,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Click() when click != null:
return click(_that);case _Scroll() when scroll != null:
return scroll(_that);case Close() when close != null:
return close(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Click value)  click,required TResult Function( _Scroll value)  scroll,required TResult Function( Close value)  close,}){
final _that = this;
switch (_that) {
case Click():
return click(_that);case _Scroll():
return scroll(_that);case Close():
return close(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Click value)?  click,TResult? Function( _Scroll value)?  scroll,TResult? Function( Close value)?  close,}){
final _that = this;
switch (_that) {
case Click() when click != null:
return click(_that);case _Scroll() when scroll != null:
return scroll(_that);case Close() when close != null:
return close(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int x,  int y)?  click,TResult Function( int offset)?  scroll,TResult Function()?  close,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Click() when click != null:
return click(_that.x,_that.y);case _Scroll() when scroll != null:
return scroll(_that.offset);case Close() when close != null:
return close();case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int x,  int y)  click,required TResult Function( int offset)  scroll,required TResult Function()  close,}) {final _that = this;
switch (_that) {
case Click():
return click(_that.x,_that.y);case _Scroll():
return scroll(_that.offset);case Close():
return close();}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int x,  int y)?  click,TResult? Function( int offset)?  scroll,TResult? Function()?  close,}) {final _that = this;
switch (_that) {
case Click() when click != null:
return click(_that.x,_that.y);case _Scroll() when scroll != null:
return scroll(_that.offset);case Close() when close != null:
return close();case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class Click implements Event {
  const Click({required this.x, required this.y,  String? $type}): $type = $type ?? 'click';
  factory Click.fromJson(Map<String, dynamic> json) => _$ClickFromJson(json);

 final  int x;
 final  int y;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of Event
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClickCopyWith<Click> get copyWith => _$ClickCopyWithImpl<Click>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClickToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Click&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,x,y);
}

@override
String toString() {
    return 'Event.click(x: $x, y: $y)';
}


}

/// @nodoc
abstract mixin class $ClickCopyWith<$Res> implements $EventCopyWith<$Res> {
  factory $ClickCopyWith(Click value, $Res Function(Click) _then) = _$ClickCopyWithImpl;
@useResult
$Res call({
 int x, int y
});




}
/// @nodoc
class _$ClickCopyWithImpl<$Res>
    implements $ClickCopyWith<$Res> {
  _$ClickCopyWithImpl(this._self, this._then);

  final Click _self;
  final $Res Function(Click) _then;

/// Create a copy of Event
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? x = null,Object? y = null,}) {
  return _then(Click(
x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as int,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
@JsonSerializable()

class _Scroll implements Event {
  const _Scroll({required this.offset,  String? $type}): $type = $type ?? 'scroll';
  factory _Scroll.fromJson(Map<String, dynamic> json) => _$ScrollFromJson(json);

 final  int offset;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of Event
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScrollCopyWith<_Scroll> get copyWith => __$ScrollCopyWithImpl<_Scroll>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScrollToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Scroll&&(identical(other.offset, offset) || other.offset == offset));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,offset);
}

@override
String toString() {
    return 'Event.scroll(offset: $offset)';
}


}

/// @nodoc
abstract mixin class _$ScrollCopyWith<$Res> implements $EventCopyWith<$Res> {
  factory _$ScrollCopyWith(_Scroll value, $Res Function(_Scroll) _then) = __$ScrollCopyWithImpl;
@useResult
$Res call({
 int offset
});




}
/// @nodoc
class __$ScrollCopyWithImpl<$Res>
    implements _$ScrollCopyWith<$Res> {
  __$ScrollCopyWithImpl(this._self, this._then);

  final _Scroll _self;
  final $Res Function(_Scroll) _then;

/// Create a copy of Event
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? offset = null,}) {
  return _then(_Scroll(
offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
@JsonSerializable()

class Close implements Event {
  const Close({ String? $type}): $type = $type ?? 'close';
  factory Close.fromJson(Map<String, dynamic> json) => _$CloseFromJson(json);



@JsonKey(name: 'kind')
final String $type;



@override
Map<String, dynamic> toJson() {
  return _$CloseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Close);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Event.close()';
}


}




// dart format on
