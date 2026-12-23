import 'package:material_ui/material_ui.dart';

class FaqCardItem {
  const FaqCardItem({
    required this.category,
    required this.question,
    required this.answer,
    required this.takeaway,
    required this.icon,
  });

  final String category;
  final String question;
  final String answer;
  final String takeaway;
  final IconData icon;
}

final List<FaqCardItem> onboardingFaqs = [
  const FaqCardItem(
    category: 'General',
    question: 'How does diaphragmatic breathing engage the diaphragm?',
    answer:
        'The diaphragm moves down as you breathe in, making room for the lungs. '
        'A gentle widening around the lower ribs can be a useful cue. '
        'Shallow chest movement is also a normal part of breathing; there is '
        'no need to force a particular shape.',
    takeaway: 'Let the lower ribs widen softly; keep the breath comfortable.',
    icon: Icons.air_rounded,
  ),
  const FaqCardItem(
    category: 'General',
    question: 'Why try a slightly longer exhale?',
    answer:
        'An unhurried exhale can make a breathing pace feel steadier and more '
        'settled. Heart-rate variability changes from moment to moment and '
        'between people, so use the rhythm as a comfort cue rather than a score.',
    takeaway: 'Try an easy exhale; never strain to reach a ratio.',
    icon: Icons.waves_rounded,
  ),
  const FaqCardItem(
    category: 'General',
    question: 'How can posture and steady pacing support focus?',
    answer:
        'A relaxed, upright position gives the ribs room to move. A pace you '
        'can maintain makes it easier to notice each breath without rushing '
        'or holding tension.',
    takeaway: 'Choose a comfortable position and a repeatable pace.',
    icon: Icons.accessibility_new_rounded,
  ),
  const FaqCardItem(
    category: 'For Men',
    question: 'How does breathing fit with core bracing and training recovery?',
    answer:
        'Coordinating a comfortable breath with light trunk engagement can '
        'help you practice control during movement. After training, easy '
        'breathing can be part of a gradual cool-down routine.',
    takeaway: 'Keep bracing light enough to breathe smoothly.',
    icon: Icons.fitness_center_rounded,
  ),
  const FaqCardItem(
    category: 'For Men',
    question: 'Can breathing habits support voice projection and composure?',
    answer:
        'Steady airflow is one useful part of speaking clearly. A few relaxed '
        'breaths before a presentation or conversation can also create a '
        'moment to collect your attention.',
    takeaway: 'Use an easy breath to pace speech, not to push your voice.',
    icon: Icons.record_voice_over_rounded,
  ),
  const FaqCardItem(
    category: 'For Women',
    question: 'How do the pelvic floor and core coordinate with breathing?',
    answer:
        'The diaphragm, abdominal wall and pelvic floor move in coordination '
        'with ordinary breathing. Notice the movement without squeezing or '
        'bearing down; keep the breath natural and comfortable.',
    takeaway: 'Notice coordination without forcing a contraction.',
    icon: Icons.self_improvement_rounded,
  ),
  const FaqCardItem(
    category: 'For Women',
    question: 'How can breathing breaks fit everyday energy and posture?',
    answer:
        'A brief pause to reset your posture and breathe at an easy pace can '
        'offer a small moment of attention during a busy day. The effect is '
        'personal, so follow what feels comfortable for you.',
    takeaway: 'Use short, comfortable pauses and adjust to how you feel.',
    icon: Icons.spa_rounded,
  ),
];

class BreathFact {
  const BreathFact({
    required this.title,
    required this.body,
    required this.tag,
  });

  final String title;
  final String body;
  final String tag;
}

final List<BreathFact> breathFacts = [
  const BreathFact(
    title: 'The diaphragm is always at work',
    body:
        'This broad muscle beneath the lungs changes shape with each breath '
        'in and out.',
    tag: 'BREATH BASICS',
  ),
  const BreathFact(
    title: 'Ribs can move in more than one direction',
    body:
        'With a relaxed breath, the lower ribs may widen gently to the sides '
        'and back.',
    tag: 'BODY AWARENESS',
  ),
  const BreathFact(
    title: 'Comfort comes before counting',
    body:
        'A smooth, easy rhythm is more useful practice than forcing a precise '
        'number of seconds.',
    tag: 'GENTLE PRACTICE',
  ),
  const BreathFact(
    title: 'Posture can make room',
    body:
        'Unclenching the jaw and letting the shoulders settle can make it '
        'easier to notice the breath.',
    tag: 'POSTURE',
  ),
  const BreathFact(
    title: 'Exhales can be unhurried',
    body:
        'Some people enjoy a slightly longer exhale. Keep it natural and '
        'return to an even pace whenever you prefer.',
    tag: 'PACING',
  ),
  const BreathFact(
    title: 'Breathing changes with activity',
    body:
        'Movement, conversation and rest all call for different rhythms; '
        'there is no single ideal pace for every moment.',
    tag: 'EVERYDAY RHYTHM',
  ),
  const BreathFact(
    title: 'A pause can be part of a routine',
    body:
        'A few comfortable breaths between tasks can help you shift '
        'attention before moving on.',
    tag: 'DAILY HABIT',
  ),
  const BreathFact(
    title: 'Notice, then adjust',
    body:
        'Pay attention to comfort and make the breath smaller or slower if '
        'that feels better.',
    tag: 'SELF-PACING',
  ),
];

class CuratedVideo {
  const CuratedVideo({
    required this.title,
    required this.channel,
    required this.duration,
    required this.youtubeUrl,
    required this.thumbnailNote,
  });

  final String title;
  final String channel;
  final String duration;
  final String youtubeUrl;
  final String thumbnailNote;
}

final List<CuratedVideo> curatedVideos = [
  const CuratedVideo(
    title: 'Diaphragmatic Breathing Basics',
    channel: 'YouTube search',
    duration: 'Video results',
    youtubeUrl:
        'https://www.youtube.com/results?search_query=diaphragmatic+breathing+basics',
    thumbnailNote: 'A clear introduction to lower-rib and belly movement',
  ),
  const CuratedVideo(
    title: 'Practice a Comfortable Belly Breath',
    channel: 'YouTube search',
    duration: 'Video results',
    youtubeUrl:
        'https://www.youtube.com/results?search_query=gentle+belly+breathing+technique',
    thumbnailNote: 'A gentle guided technique for everyday practice',
  ),
  const CuratedVideo(
    title: 'Breathing Posture and Rib Movement',
    channel: 'YouTube search',
    duration: 'Video results',
    youtubeUrl:
        'https://www.youtube.com/results?search_query=breathing+posture+rib+cage+movement',
    thumbnailNote: 'Explore how a relaxed posture changes the breathing space',
  ),
  const CuratedVideo(
    title: 'Easy Paced Breathing Practice',
    channel: 'YouTube search',
    duration: 'Video results',
    youtubeUrl:
        'https://www.youtube.com/results?search_query=easy+paced+breathing+practice+longer+exhale',
    thumbnailNote: 'Try a steady rhythm with an unforced exhale',
  ),
];