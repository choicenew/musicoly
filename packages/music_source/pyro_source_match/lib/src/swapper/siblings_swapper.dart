import 'package:flutter/foundation.dart';

/// 变体候选池与切源纠错管理器
class SiblingsSwapper {
  final Map<String, dynamic> activeCandidate;
  final List<Map<String, dynamic>> siblings;

  SiblingsSwapper({
    required this.activeCandidate,
    required this.siblings,
  });

  /// 切换指定索引的候选源
  SiblingsSwapper? swapWithIndex(int index) {
    if (index < 0 || index >= siblings.length) return null;
    return swapWithCandidate(siblings[index]);
  }

  /// 切换指定候选源
  SiblingsSwapper? swapWithCandidate(Map<String, dynamic> candidate) {
    final candidateId = candidate['id']?.toString();
    final activeId = activeCandidate['id']?.toString();
    if (candidateId == null || candidateId == activeId) return null;

    final newSiblings = siblings.where((s) => s['id']?.toString() != candidateId).toList();
    if (activeId != null) {
      newSiblings.insert(0, activeCandidate);
    }

    return SiblingsSwapper(
      activeCandidate: candidate,
      siblings: newSiblings,
    );
  }
}
