enum AudioEngineFailure implements Exception {
  initializationFailed,
  outputUnavailable,
  unsupportedSource,
  unsupportedFormat,
  sourceUnavailable,
  storageUnavailable,
  operationFailed,
  disposed,
}
