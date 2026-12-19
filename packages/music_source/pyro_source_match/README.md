# pyro_source_match

多源对等匹配、打分重排与候选源切换引擎包。

## 💡 核心职责

1. **`SourceMatcher`**: 对多源提取的音轨或媒体候选进行加权打分匹配与重排，输出 `SourcedMatchResult`。
2. **`RankScorer`**: 基于音轨名、艺术家与相似度进行匹配打分。
3. **`SiblingsSwapper`**: 备选同名资源源（Siblings）动态一键无缝切换器。
