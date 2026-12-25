enum AudioEngineFailure implements Exception {
  initializationFailed,
  unsupportedSource,
  unsupportedFormat,
  sourceUnavailable,
  operationFailed,
  disposed,
}
