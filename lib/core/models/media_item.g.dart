// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MediaItemImpl _$$MediaItemImplFromJson(Map<String, dynamic> json) =>
    _$MediaItemImpl(
      id: json['id'] as String,
      filePath: json['filePath'] as String,
      thumbnailPath: json['thumbnailPath'] as String,
      type: $enumDecode(_$MediaTypeEnumMap, json['type']),
      capturedAt: DateTime.parse(json['capturedAt'] as String),
      importedAt: DateTime.parse(json['importedAt'] as String),
      fileSizeBytes: (json['fileSizeBytes'] as num).toInt(),
      width: (json['width'] as num).toInt(),
      height: (json['height'] as num).toInt(),
      videoDuration: json['videoDuration'] == null
          ? null
          : Duration(microseconds: (json['videoDuration'] as num).toInt()),
      originalFileName: json['originalFileName'] as String?,
      albumId: json['albumId'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$$MediaItemImplToJson(_$MediaItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'filePath': instance.filePath,
      'thumbnailPath': instance.thumbnailPath,
      'type': _$MediaTypeEnumMap[instance.type]!,
      'capturedAt': instance.capturedAt.toIso8601String(),
      'importedAt': instance.importedAt.toIso8601String(),
      'fileSizeBytes': instance.fileSizeBytes,
      'width': instance.width,
      'height': instance.height,
      'videoDuration': instance.videoDuration?.inMicroseconds,
      'originalFileName': instance.originalFileName,
      'albumId': instance.albumId,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
    };

const _$MediaTypeEnumMap = {
  MediaType.photo: 'photo',
  MediaType.video: 'video',
};
