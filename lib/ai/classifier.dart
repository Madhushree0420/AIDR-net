String classifyEmergency(String message) {

  message = message.toLowerCase();

  if (message.contains("fire") ||
      message.contains("smoke") ||
      message.contains("burn")) {
    return "🔥 Fire Emergency";
  }

  if (message.contains("flood") ||
      message.contains("water") ||
      message.contains("rain")) {
    return "🌊 Flood Alert";
  }

  if (message.contains("medical") ||
      message.contains("doctor") ||
      message.contains("injured") ||
      message.contains("accident")) {
    return "🚑 Medical Emergency";
  }

  if (message.contains("food") ||
      message.contains("water supply") ||
      message.contains("hungry")) {
    return "🍞 Resource Needed";
  }

  if (message.contains("trapped") ||
      message.contains("rescue")) {
    return "⚠️ Rescue Required";
  }

  return "ℹ️ General Emergency";
}