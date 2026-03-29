enum MediaType {
  photo,
  video;

  static MediaType fromString(String value) {
    return MediaType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MediaType.photo,
    );
  }
}
