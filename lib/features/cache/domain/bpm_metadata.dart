int? resolveTrackBpm({required int? jellyfinBpm, required int? audioMuseBpm}) {
  return jellyfinBpm ?? audioMuseBpm;
}
