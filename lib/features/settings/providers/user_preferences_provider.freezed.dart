// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_preferences_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UserPreferencesState {

 ThemeMode get themeMode; bool get amoledDark; bool get albumColorSync; int get accentColorValue; String? get timeZone; bool get use24HourFormat; String get audioQuality; bool get volumeNormalization; bool get skipSilence; int get crossfadeDuration; String? get localeCode; bool get autoStart; bool get minimizeToTray; bool get mediaKeyControl; bool get systemNotifications; Map<String, bool> get scrobblerEnabledStates;
/// Create a copy of UserPreferencesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserPreferencesStateCopyWith<UserPreferencesState> get copyWith => _$UserPreferencesStateCopyWithImpl<UserPreferencesState>(this as UserPreferencesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UserPreferencesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserPreferencesState&&(identical(other.themeMode, _this.themeMode) || other.themeMode == _this.themeMode)&&(identical(other.amoledDark, _this.amoledDark) || other.amoledDark == _this.amoledDark)&&(identical(other.albumColorSync, _this.albumColorSync) || other.albumColorSync == _this.albumColorSync)&&(identical(other.accentColorValue, _this.accentColorValue) || other.accentColorValue == _this.accentColorValue)&&(identical(other.timeZone, _this.timeZone) || other.timeZone == _this.timeZone)&&(identical(other.use24HourFormat, _this.use24HourFormat) || other.use24HourFormat == _this.use24HourFormat)&&(identical(other.audioQuality, _this.audioQuality) || other.audioQuality == _this.audioQuality)&&(identical(other.volumeNormalization, _this.volumeNormalization) || other.volumeNormalization == _this.volumeNormalization)&&(identical(other.skipSilence, _this.skipSilence) || other.skipSilence == _this.skipSilence)&&(identical(other.crossfadeDuration, _this.crossfadeDuration) || other.crossfadeDuration == _this.crossfadeDuration)&&(identical(other.localeCode, _this.localeCode) || other.localeCode == _this.localeCode)&&(identical(other.autoStart, _this.autoStart) || other.autoStart == _this.autoStart)&&(identical(other.minimizeToTray, _this.minimizeToTray) || other.minimizeToTray == _this.minimizeToTray)&&(identical(other.mediaKeyControl, _this.mediaKeyControl) || other.mediaKeyControl == _this.mediaKeyControl)&&(identical(other.systemNotifications, _this.systemNotifications) || other.systemNotifications == _this.systemNotifications)&&const DeepCollectionEquality().equals(other.scrobblerEnabledStates, _this.scrobblerEnabledStates));
}


@override
int get hashCode {
  final _this = this as UserPreferencesState;
  return Object.hash(runtimeType,_this.themeMode,_this.amoledDark,_this.albumColorSync,_this.accentColorValue,_this.timeZone,_this.use24HourFormat,_this.audioQuality,_this.volumeNormalization,_this.skipSilence,_this.crossfadeDuration,_this.localeCode,_this.autoStart,_this.minimizeToTray,_this.mediaKeyControl,_this.systemNotifications,const DeepCollectionEquality().hash(_this.scrobblerEnabledStates));
}

@override
String toString() {
  final _this = this as UserPreferencesState;
  return 'UserPreferencesState(themeMode: ${_this.themeMode}, amoledDark: ${_this.amoledDark}, albumColorSync: ${_this.albumColorSync}, accentColorValue: ${_this.accentColorValue}, timeZone: ${_this.timeZone}, use24HourFormat: ${_this.use24HourFormat}, audioQuality: ${_this.audioQuality}, volumeNormalization: ${_this.volumeNormalization}, skipSilence: ${_this.skipSilence}, crossfadeDuration: ${_this.crossfadeDuration}, localeCode: ${_this.localeCode}, autoStart: ${_this.autoStart}, minimizeToTray: ${_this.minimizeToTray}, mediaKeyControl: ${_this.mediaKeyControl}, systemNotifications: ${_this.systemNotifications}, scrobblerEnabledStates: ${_this.scrobblerEnabledStates})';
}


}

/// @nodoc
abstract mixin class $UserPreferencesStateCopyWith<$Res>  {
  factory $UserPreferencesStateCopyWith(UserPreferencesState value, $Res Function(UserPreferencesState) _then) = _$UserPreferencesStateCopyWithImpl;
@useResult
$Res call({
 ThemeMode themeMode, bool amoledDark, bool albumColorSync, int accentColorValue, String? timeZone, bool use24HourFormat, String audioQuality, bool volumeNormalization, bool skipSilence, int crossfadeDuration, String? localeCode, bool autoStart, bool minimizeToTray, bool mediaKeyControl, bool systemNotifications, Map<String, bool> scrobblerEnabledStates
});




}
/// @nodoc
class _$UserPreferencesStateCopyWithImpl<$Res>
    implements $UserPreferencesStateCopyWith<$Res> {
  _$UserPreferencesStateCopyWithImpl(this._self, this._then);

  final UserPreferencesState _self;
  final $Res Function(UserPreferencesState) _then;

/// Create a copy of UserPreferencesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? themeMode = null,Object? amoledDark = null,Object? albumColorSync = null,Object? accentColorValue = null,Object? timeZone = freezed,Object? use24HourFormat = null,Object? audioQuality = null,Object? volumeNormalization = null,Object? skipSilence = null,Object? crossfadeDuration = null,Object? localeCode = freezed,Object? autoStart = null,Object? minimizeToTray = null,Object? mediaKeyControl = null,Object? systemNotifications = null,Object? scrobblerEnabledStates = null,}) {
  return _then(UserPreferencesState(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as ThemeMode,amoledDark: null == amoledDark ? _self.amoledDark : amoledDark // ignore: cast_nullable_to_non_nullable
as bool,albumColorSync: null == albumColorSync ? _self.albumColorSync : albumColorSync // ignore: cast_nullable_to_non_nullable
as bool,accentColorValue: null == accentColorValue ? _self.accentColorValue : accentColorValue // ignore: cast_nullable_to_non_nullable
as int,timeZone: freezed == timeZone ? _self.timeZone : timeZone // ignore: cast_nullable_to_non_nullable
as String?,use24HourFormat: null == use24HourFormat ? _self.use24HourFormat : use24HourFormat // ignore: cast_nullable_to_non_nullable
as bool,audioQuality: null == audioQuality ? _self.audioQuality : audioQuality // ignore: cast_nullable_to_non_nullable
as String,volumeNormalization: null == volumeNormalization ? _self.volumeNormalization : volumeNormalization // ignore: cast_nullable_to_non_nullable
as bool,skipSilence: null == skipSilence ? _self.skipSilence : skipSilence // ignore: cast_nullable_to_non_nullable
as bool,crossfadeDuration: null == crossfadeDuration ? _self.crossfadeDuration : crossfadeDuration // ignore: cast_nullable_to_non_nullable
as int,localeCode: freezed == localeCode ? _self.localeCode : localeCode // ignore: cast_nullable_to_non_nullable
as String?,autoStart: null == autoStart ? _self.autoStart : autoStart // ignore: cast_nullable_to_non_nullable
as bool,minimizeToTray: null == minimizeToTray ? _self.minimizeToTray : minimizeToTray // ignore: cast_nullable_to_non_nullable
as bool,mediaKeyControl: null == mediaKeyControl ? _self.mediaKeyControl : mediaKeyControl // ignore: cast_nullable_to_non_nullable
as bool,systemNotifications: null == systemNotifications ? _self.systemNotifications : systemNotifications // ignore: cast_nullable_to_non_nullable
as bool,scrobblerEnabledStates: null == scrobblerEnabledStates ? _self.scrobblerEnabledStates : scrobblerEnabledStates // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}

}


/// Adds pattern-matching-related methods to [UserPreferencesState].
extension UserPreferencesStatePatterns on UserPreferencesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserPreferencesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserPreferencesState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserPreferencesState value)  $default,){
final _that = this;
switch (_that) {
case _UserPreferencesState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserPreferencesState value)?  $default,){
final _that = this;
switch (_that) {
case _UserPreferencesState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ThemeMode themeMode,  bool amoledDark,  bool albumColorSync,  int accentColorValue,  String? timeZone,  bool use24HourFormat,  String audioQuality,  bool volumeNormalization,  bool skipSilence,  int crossfadeDuration,  String? localeCode,  bool autoStart,  bool minimizeToTray,  bool mediaKeyControl,  bool systemNotifications,  Map<String, bool> scrobblerEnabledStates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserPreferencesState() when $default != null:
return $default(_that.themeMode,_that.amoledDark,_that.albumColorSync,_that.accentColorValue,_that.timeZone,_that.use24HourFormat,_that.audioQuality,_that.volumeNormalization,_that.skipSilence,_that.crossfadeDuration,_that.localeCode,_that.autoStart,_that.minimizeToTray,_that.mediaKeyControl,_that.systemNotifications,_that.scrobblerEnabledStates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ThemeMode themeMode,  bool amoledDark,  bool albumColorSync,  int accentColorValue,  String? timeZone,  bool use24HourFormat,  String audioQuality,  bool volumeNormalization,  bool skipSilence,  int crossfadeDuration,  String? localeCode,  bool autoStart,  bool minimizeToTray,  bool mediaKeyControl,  bool systemNotifications,  Map<String, bool> scrobblerEnabledStates)  $default,) {final _that = this;
switch (_that) {
case _UserPreferencesState():
return $default(_that.themeMode,_that.amoledDark,_that.albumColorSync,_that.accentColorValue,_that.timeZone,_that.use24HourFormat,_that.audioQuality,_that.volumeNormalization,_that.skipSilence,_that.crossfadeDuration,_that.localeCode,_that.autoStart,_that.minimizeToTray,_that.mediaKeyControl,_that.systemNotifications,_that.scrobblerEnabledStates);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ThemeMode themeMode,  bool amoledDark,  bool albumColorSync,  int accentColorValue,  String? timeZone,  bool use24HourFormat,  String audioQuality,  bool volumeNormalization,  bool skipSilence,  int crossfadeDuration,  String? localeCode,  bool autoStart,  bool minimizeToTray,  bool mediaKeyControl,  bool systemNotifications,  Map<String, bool> scrobblerEnabledStates)?  $default,) {final _that = this;
switch (_that) {
case _UserPreferencesState() when $default != null:
return $default(_that.themeMode,_that.amoledDark,_that.albumColorSync,_that.accentColorValue,_that.timeZone,_that.use24HourFormat,_that.audioQuality,_that.volumeNormalization,_that.skipSilence,_that.crossfadeDuration,_that.localeCode,_that.autoStart,_that.minimizeToTray,_that.mediaKeyControl,_that.systemNotifications,_that.scrobblerEnabledStates);case _:
  return null;

}
}

}

/// @nodoc


class _UserPreferencesState extends UserPreferencesState {
  const _UserPreferencesState({this.themeMode = ThemeMode.system, this.amoledDark = false, this.albumColorSync = true, this.accentColorValue = 0xFFC84B31, this.timeZone, this.use24HourFormat = false, this.audioQuality = 'high', this.volumeNormalization = true, this.skipSilence = false, this.crossfadeDuration = 0, this.localeCode, this.autoStart = false, this.minimizeToTray = true, this.mediaKeyControl = true, this.systemNotifications = true,  Map<String, bool> scrobblerEnabledStates = const {}}): _scrobblerEnabledStates = scrobblerEnabledStates,super._();
  

@override@JsonKey() final  ThemeMode themeMode;
@override@JsonKey() final  bool amoledDark;
@override@JsonKey() final  bool albumColorSync;
@override@JsonKey() final  int accentColorValue;
@override final  String? timeZone;
@override@JsonKey() final  bool use24HourFormat;
@override@JsonKey() final  String audioQuality;
@override@JsonKey() final  bool volumeNormalization;
@override@JsonKey() final  bool skipSilence;
@override@JsonKey() final  int crossfadeDuration;
@override final  String? localeCode;
@override@JsonKey() final  bool autoStart;
@override@JsonKey() final  bool minimizeToTray;
@override@JsonKey() final  bool mediaKeyControl;
@override@JsonKey() final  bool systemNotifications;
 final  Map<String, bool> _scrobblerEnabledStates;
@override@JsonKey() Map<String, bool> get scrobblerEnabledStates {
  if (_scrobblerEnabledStates is EqualUnmodifiableMapView) return _scrobblerEnabledStates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_scrobblerEnabledStates);
}


/// Create a copy of UserPreferencesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserPreferencesStateCopyWith<_UserPreferencesState> get copyWith => __$UserPreferencesStateCopyWithImpl<_UserPreferencesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserPreferencesState&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.amoledDark, amoledDark) || other.amoledDark == amoledDark)&&(identical(other.albumColorSync, albumColorSync) || other.albumColorSync == albumColorSync)&&(identical(other.accentColorValue, accentColorValue) || other.accentColorValue == accentColorValue)&&(identical(other.timeZone, timeZone) || other.timeZone == timeZone)&&(identical(other.use24HourFormat, use24HourFormat) || other.use24HourFormat == use24HourFormat)&&(identical(other.audioQuality, audioQuality) || other.audioQuality == audioQuality)&&(identical(other.volumeNormalization, volumeNormalization) || other.volumeNormalization == volumeNormalization)&&(identical(other.skipSilence, skipSilence) || other.skipSilence == skipSilence)&&(identical(other.crossfadeDuration, crossfadeDuration) || other.crossfadeDuration == crossfadeDuration)&&(identical(other.localeCode, localeCode) || other.localeCode == localeCode)&&(identical(other.autoStart, autoStart) || other.autoStart == autoStart)&&(identical(other.minimizeToTray, minimizeToTray) || other.minimizeToTray == minimizeToTray)&&(identical(other.mediaKeyControl, mediaKeyControl) || other.mediaKeyControl == mediaKeyControl)&&(identical(other.systemNotifications, systemNotifications) || other.systemNotifications == systemNotifications)&&const DeepCollectionEquality().equals(other.scrobblerEnabledStates, _scrobblerEnabledStates));
}


@override
int get hashCode {
    return Object.hash(runtimeType,themeMode,amoledDark,albumColorSync,accentColorValue,timeZone,use24HourFormat,audioQuality,volumeNormalization,skipSilence,crossfadeDuration,localeCode,autoStart,minimizeToTray,mediaKeyControl,systemNotifications,const DeepCollectionEquality().hash(_scrobblerEnabledStates));
}

@override
String toString() {
    return 'UserPreferencesState(themeMode: $themeMode, amoledDark: $amoledDark, albumColorSync: $albumColorSync, accentColorValue: $accentColorValue, timeZone: $timeZone, use24HourFormat: $use24HourFormat, audioQuality: $audioQuality, volumeNormalization: $volumeNormalization, skipSilence: $skipSilence, crossfadeDuration: $crossfadeDuration, localeCode: $localeCode, autoStart: $autoStart, minimizeToTray: $minimizeToTray, mediaKeyControl: $mediaKeyControl, systemNotifications: $systemNotifications, scrobblerEnabledStates: $scrobblerEnabledStates)';
}


}

/// @nodoc
abstract mixin class _$UserPreferencesStateCopyWith<$Res> implements $UserPreferencesStateCopyWith<$Res> {
  factory _$UserPreferencesStateCopyWith(_UserPreferencesState value, $Res Function(_UserPreferencesState) _then) = __$UserPreferencesStateCopyWithImpl;
@override @useResult
$Res call({
 ThemeMode themeMode, bool amoledDark, bool albumColorSync, int accentColorValue, String? timeZone, bool use24HourFormat, String audioQuality, bool volumeNormalization, bool skipSilence, int crossfadeDuration, String? localeCode, bool autoStart, bool minimizeToTray, bool mediaKeyControl, bool systemNotifications, Map<String, bool> scrobblerEnabledStates
});




}
/// @nodoc
class __$UserPreferencesStateCopyWithImpl<$Res>
    implements _$UserPreferencesStateCopyWith<$Res> {
  __$UserPreferencesStateCopyWithImpl(this._self, this._then);

  final _UserPreferencesState _self;
  final $Res Function(_UserPreferencesState) _then;

/// Create a copy of UserPreferencesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? themeMode = null,Object? amoledDark = null,Object? albumColorSync = null,Object? accentColorValue = null,Object? timeZone = freezed,Object? use24HourFormat = null,Object? audioQuality = null,Object? volumeNormalization = null,Object? skipSilence = null,Object? crossfadeDuration = null,Object? localeCode = freezed,Object? autoStart = null,Object? minimizeToTray = null,Object? mediaKeyControl = null,Object? systemNotifications = null,Object? scrobblerEnabledStates = null,}) {
  return _then(_UserPreferencesState(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as ThemeMode,amoledDark: null == amoledDark ? _self.amoledDark : amoledDark // ignore: cast_nullable_to_non_nullable
as bool,albumColorSync: null == albumColorSync ? _self.albumColorSync : albumColorSync // ignore: cast_nullable_to_non_nullable
as bool,accentColorValue: null == accentColorValue ? _self.accentColorValue : accentColorValue // ignore: cast_nullable_to_non_nullable
as int,timeZone: freezed == timeZone ? _self.timeZone : timeZone // ignore: cast_nullable_to_non_nullable
as String?,use24HourFormat: null == use24HourFormat ? _self.use24HourFormat : use24HourFormat // ignore: cast_nullable_to_non_nullable
as bool,audioQuality: null == audioQuality ? _self.audioQuality : audioQuality // ignore: cast_nullable_to_non_nullable
as String,volumeNormalization: null == volumeNormalization ? _self.volumeNormalization : volumeNormalization // ignore: cast_nullable_to_non_nullable
as bool,skipSilence: null == skipSilence ? _self.skipSilence : skipSilence // ignore: cast_nullable_to_non_nullable
as bool,crossfadeDuration: null == crossfadeDuration ? _self.crossfadeDuration : crossfadeDuration // ignore: cast_nullable_to_non_nullable
as int,localeCode: freezed == localeCode ? _self.localeCode : localeCode // ignore: cast_nullable_to_non_nullable
as String?,autoStart: null == autoStart ? _self.autoStart : autoStart // ignore: cast_nullable_to_non_nullable
as bool,minimizeToTray: null == minimizeToTray ? _self.minimizeToTray : minimizeToTray // ignore: cast_nullable_to_non_nullable
as bool,mediaKeyControl: null == mediaKeyControl ? _self.mediaKeyControl : mediaKeyControl // ignore: cast_nullable_to_non_nullable
as bool,systemNotifications: null == systemNotifications ? _self.systemNotifications : systemNotifications // ignore: cast_nullable_to_non_nullable
as bool,scrobblerEnabledStates: null == scrobblerEnabledStates ? _self._scrobblerEnabledStates : scrobblerEnabledStates // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}


}

// dart format on
