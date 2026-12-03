extension MapExtension<K, V> on Map<K, V> {
  Map<K, V> filterNulls() {
    final m = this;

    m.removeWhere((key, value) => value == null);
    return m;
  }
}
