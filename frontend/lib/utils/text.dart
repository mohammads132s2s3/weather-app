String sentenceCase(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

String titleCase(String s) => s
    .split(' ')
    .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
    .join(' ');
