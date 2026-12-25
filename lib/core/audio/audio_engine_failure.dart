enum AudioEngineFailure implements Exception {
  initializationFailed,
  outputUnavailable,
  unsupportedSource,
  unsupportedFormat,
  sourceUnavailable,
  operationFailed,
  disposed,
}
