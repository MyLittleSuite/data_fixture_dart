// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shape.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
Shape _$ShapeFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'circle':
          return Circle.fromJson(
            json
          );
                case 'square':
          return _Square.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'runtimeType',
  'Shape',
  'Invalid union type "${json['runtimeType']}"!'
);
        }
      
}

/// @nodoc
mixin _$Shape {

 int get id;
/// Create a copy of Shape
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShapeCopyWith<Shape> get copyWith => _$ShapeCopyWithImpl<Shape>(this as Shape, _$identity);

  /// Serializes this Shape to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Shape;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Shape&&(identical(other.id, _this.id) || other.id == _this.id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Shape;
  return Object.hash(runtimeType,_this.id);
}

@override
String toString() {
  final _this = this as Shape;
  return 'Shape(id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $ShapeCopyWith<$Res>  {
  factory $ShapeCopyWith(Shape value, $Res Function(Shape) _then) = _$ShapeCopyWithImpl;
@useResult
$Res call({
 int id
});




}
/// @nodoc
class _$ShapeCopyWithImpl<$Res>
    implements $ShapeCopyWith<$Res> {
  _$ShapeCopyWithImpl(this._self, this._then);

  final Shape _self;
  final $Res Function(Shape) _then;

/// Create a copy of Shape
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Shape].
extension ShapePatterns on Shape {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Circle value)?  circle,TResult Function( _Square value)?  square,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Circle() when circle != null:
return circle(_that);case _Square() when square != null:
return square(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Circle value)  circle,required TResult Function( _Square value)  square,}){
final _that = this;
switch (_that) {
case Circle():
return circle(_that);case _Square():
return square(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Circle value)?  circle,TResult? Function( _Square value)?  square,}){
final _that = this;
switch (_that) {
case Circle() when circle != null:
return circle(_that);case _Square() when square != null:
return square(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int id, @Fake.integer(min: 1, max: 9)  int radius)?  circle,TResult Function( int id, @Fake.integer(min: 1, max: 9)  int side)?  square,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Circle() when circle != null:
return circle(_that.id,_that.radius);case _Square() when square != null:
return square(_that.id,_that.side);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int id, @Fake.integer(min: 1, max: 9)  int radius)  circle,required TResult Function( int id, @Fake.integer(min: 1, max: 9)  int side)  square,}) {final _that = this;
switch (_that) {
case Circle():
return circle(_that.id,_that.radius);case _Square():
return square(_that.id,_that.side);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int id, @Fake.integer(min: 1, max: 9)  int radius)?  circle,TResult? Function( int id, @Fake.integer(min: 1, max: 9)  int side)?  square,}) {final _that = this;
switch (_that) {
case Circle() when circle != null:
return circle(_that.id,_that.radius);case _Square() when square != null:
return square(_that.id,_that.side);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class Circle implements Shape {
  const Circle({required this.id, @Fake.integer(min: 1, max: 9) required this.radius,  String? $type}): $type = $type ?? 'circle';
  factory Circle.fromJson(Map<String, dynamic> json) => _$CircleFromJson(json);

@override final  int id;
@Fake.integer(min: 1, max: 9) final  int radius;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of Shape
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CircleCopyWith<Circle> get copyWith => _$CircleCopyWithImpl<Circle>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CircleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Circle&&(identical(other.id, id) || other.id == id)&&(identical(other.radius, radius) || other.radius == radius));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,radius);
}

@override
String toString() {
    return 'Shape.circle(id: $id, radius: $radius)';
}


}

/// @nodoc
abstract mixin class $CircleCopyWith<$Res> implements $ShapeCopyWith<$Res> {
  factory $CircleCopyWith(Circle value, $Res Function(Circle) _then) = _$CircleCopyWithImpl;
@override @useResult
$Res call({
 int id,@Fake.integer(min: 1, max: 9) int radius
});




}
/// @nodoc
class _$CircleCopyWithImpl<$Res>
    implements $CircleCopyWith<$Res> {
  _$CircleCopyWithImpl(this._self, this._then);

  final Circle _self;
  final $Res Function(Circle) _then;

/// Create a copy of Shape
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? radius = null,}) {
  return _then(Circle(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,radius: null == radius ? _self.radius : radius // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
@JsonSerializable()

class _Square implements Shape {
  const _Square({required this.id, @Fake.integer(min: 1, max: 9) required this.side,  String? $type}): $type = $type ?? 'square';
  factory _Square.fromJson(Map<String, dynamic> json) => _$SquareFromJson(json);

@override final  int id;
@Fake.integer(min: 1, max: 9) final  int side;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of Shape
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SquareCopyWith<_Square> get copyWith => __$SquareCopyWithImpl<_Square>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SquareToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Square&&(identical(other.id, id) || other.id == id)&&(identical(other.side, side) || other.side == side));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,side);
}

@override
String toString() {
    return 'Shape.square(id: $id, side: $side)';
}


}

/// @nodoc
abstract mixin class _$SquareCopyWith<$Res> implements $ShapeCopyWith<$Res> {
  factory _$SquareCopyWith(_Square value, $Res Function(_Square) _then) = __$SquareCopyWithImpl;
@override @useResult
$Res call({
 int id,@Fake.integer(min: 1, max: 9) int side
});




}
/// @nodoc
class __$SquareCopyWithImpl<$Res>
    implements _$SquareCopyWith<$Res> {
  __$SquareCopyWithImpl(this._self, this._then);

  final _Square _self;
  final $Res Function(_Square) _then;

/// Create a copy of Shape
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? side = null,}) {
  return _then(_Square(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,side: null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
