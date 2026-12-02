String twoDigits(int value) => value.toString().padLeft(2, '0');

String formatDate(DateTime date) {
  return '${twoDigits(date.day)}/${twoDigits(date.month)}/${date.year}';
}

String formatTime(DateTime date) {
  return '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String monthShort(DateTime date) => _months[date.month - 1];

String formatLongDate(DateTime date) {
  return '${date.day} ${monthShort(date)} ${date.year}';
}
