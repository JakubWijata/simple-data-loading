import 'package:freezed_annotation/freezed_annotation.dart';

part 'phon.freezed.dart';
part 'phon.g.dart';

@freezed
abstract class Phon with _$Phon {
  const factory Phon({required String id, required String? name}) = _Phon;

  factory Phon.fromJson(Map<String, Object?> json) => _$PhonFromJson(json);
}
