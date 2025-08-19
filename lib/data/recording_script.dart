class RecordingScript {
  static const List<String> scriptLines = [
    "Hello, my name is [Your Name].",
    "I was born on [Your Birth Date] in [Your Birth Place].",
    "I currently reside at [Your Current Address].",
    "I work as [Your Job Title] at [Your Company].",
    "My educational background includes [Your Education].",
    "My contact number is [Your Phone Number].",
    "You can reach me at [Your Email Address].",
    "I am here today for [Purpose of Meeting/Event].",
    "My company specializes in [Business Description].",
    "We generated revenue of [Revenue Amount] last year.",
    "Our growth rate is [Growth Percentage].",
    "For this project, we are investing [Investment Amount].",
    "I enjoy [Your Hobbies/Interests] outside of work.",
    "I am looking forward to [Future Plans/Goals].",
    "Thank you for your time and consideration.",
  ];

  static const List<String> shortScriptLines = [
    "Hello, I'm [Your Name].",
    "I'm from [Your City], [Your State].",
    "I work at [Your Company].",
    "My contact is [Your Phone].",
    "I'm here for [Purpose].",
    "Thank you.",
  ];

  static String getScriptLine(int index) {
    if (index >= 0 && index < scriptLines.length) {
      return scriptLines[index];
    }
    return "Script completed.";
  }

  static String getShortScriptLine(int index) {
    if (index >= 0 && index < shortScriptLines.length) {
      return shortScriptLines[index];
    }
    return "Script completed.";
  }

  static int getTotalLines() {
    return scriptLines.length;
  }

  static int getShortScriptTotalLines() {
    return shortScriptLines.length;
  }

  static String getPlaceholderText(String line) {
    return line.replaceAll(RegExp(r'\[.*?\]'), '_____');
  }
}
