/// Mood categories for dynamic theme generation (Folia / Feishin style).
enum MoodType {
  chill('Chill', 'Calm, airy, and relaxed'),
  energetic('Energetic', 'Vibrant, upbeat, and punchy'),
  melancholy('Melancholy', 'Deep, atmospheric, and moody'),
  focus('Focus', 'Clean, balanced, and distraction-free'),
  warm('Warm', 'Cozy, golden, and acoustic'),
  midnight('Midnight', 'Ultra-dark, neon-accented, and late-night'),
  vibrant('Vibrant', 'High-contrast, vivid, and expressive');

  final String label;
  final String description;

  const MoodType(this.label, this.description);
}
