enum MascotState {
  happy,
  confused,
  sleepy,
  encouraging,
  distracted,
}

extension MascotStateData on MascotState {
  String get message {
    switch (this) {
      case MascotState.happy:
        return "Hi, ready to learn?";
      case MascotState.confused:
        return "Want a quick explanation?";
      case MascotState.sleepy:
        return "Let's wake up with a quick stretch!";
      case MascotState.encouraging:
        return "You're doing great! Keep it up!";
      case MascotState.distracted:
        return "Stay focused!";
    }
  }

  String get emoji {
    switch (this) {
      case MascotState.happy:
        return "😊";
      case MascotState.confused:
        return "😕";
      case MascotState.sleepy:
        return "😴";
      case MascotState.encouraging:
        return "💪";
      case MascotState.distracted:
        return "🙄";
    }
  }
}
