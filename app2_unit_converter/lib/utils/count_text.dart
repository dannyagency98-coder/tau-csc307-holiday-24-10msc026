String countText(int count, String noun) {
  return count == 1 ? '1 $noun' : '$count ${noun}s';
}
