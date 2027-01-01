/// The gains of [standardBands] in each preset.
const builtInGains = <String, List<double>>{
  'flat': [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  'Rock': [4, 3, 2, 0, -2, -1, 1, 3, 4, 3],
  'Pop': [-1, 1, 2, 3, 2, 0, -1, -1, 1, 2],
  'Jazz': [3, 2, 1, 0, -1, 0, 1, 2, 3, 2],
  'classical': [2, 1, 0, 0, -1, -1, 0, 1, 2, 3],
  'Electronic': [5, 4, 2, 0, -2, -1, 1, 2, 4, 4],
  'Hip-hop': [5, 4, 3, 1, 0, -1, 0, 1, 2, 1],
  'bassBoost': [6, 5, 4, 2, 0, 0, 0, 0, 0, 0],
  'trebleBoost': [0, 0, 0, 0, 0, 1, 2, 4, 5, 6],
  'vocal': [-3, -2, -1, 0, 2, 4, 4, 2, 0, -2],
};
