# Changelog

## 0.1.0

Initial release.

- `josa` / `pickJosa` — particle selection for 18 pairs, with the `으로/로`
  ㄹ-batchim exception and digit/Latin-letter final-sound fallback.
- `sinoKorean` / `nativeKorean` / `nativeKoreanCounter` — number-to-Korean
  readings (한자어 / 고유어 / attributive 단위 form).
- `getChoseong` / `choseongIncludes` — 초성 (initial-consonant) extraction and
  search.
- `disassemble` / `assemble` — jamo decomposition and composition with vowel/coda
  compounding and 연음 (resyllabification).
- `hasBatchim` / `getBatchim` — batchim detection (with single/double filter).
- `composeSyllable` / `decomposeSyllable` / `isHangulSyllable` / `isHangulJamo`
  — low-level syllable math.
