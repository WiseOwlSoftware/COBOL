- **D-KEY-LOCALE — an indexed file whose key sequence is locale based (§2023:12.4.5.7) and its locale
  conditions.** The operation that requires the locale (§2023:8.2.1) is the **OPEN**, because the sequence is a fixed file
  attribute (§2023:12.4.5.7.4 GR1) that a creating OPEN sets and an OPEN of a present file compares (§2023:14.9.27.4 GR10).
  **With EC-LOCALE-MISSING checking enabled**, an OPEN that finds the file or would create it is unsuccessful with I-O
  status **'30'** (§2023:9.1.13.6 GR1: no other value names the cause), the file is neither created nor changed, and the condition's
  procedure runs after the status is stored (§2023:9.1.13.1): a USE procedure for the file or its open mode, else one for the
  exception-name, or a WHEN phrase. The missing locale is answered before the attribute comparison, so it is never '39'. An
  OPEN that finds no file and creates none needs no sequence: '35', or '05' for an OPTIONAL file opened INPUT. The implicit
  OPEN of a SORT or MERGE is an OPEN like any other. **With the checking not enabled** (§2023:14.6.13.1.3 GR8 leaves the
  outcome to the implementor) the OPEN is successful and the keys are ordered by the root locale, as every other
  comparison under a missing locale is; the file's recorded sequence is the root's, so opening it again under the same clause
  is no conflict. The open file keeps the sequence it was opened with, so no READ, WRITE, REWRITE, DELETE or START
  raises EC-LOCALE-MISSING, whatever its own checking. **EC-LOCALE-INCOMPATIBLE** (§2023:8.8.4.2.11, L6) belongs to the
  statement whose key is not well-formed UTF-16: with the checking enabled that READ by key, WRITE, REWRITE, DELETE or START
  is unsuccessful with the implementor-defined status **'9A'** (A.1 item 110) and the file is unchanged; without it the
  statement goes on in the order the collation gives every code unit. <!-- maintainers: Witnesses:
  `conformance:cases/12.4.5.7-COLLATING-SEQUENCE/pb7910_missing_locale_key_sequence_open`,
  `conformance:wiseowl/cases/12.4.5.7-COLLATING-SEQUENCE/pb7910_missing_locale_open_modes`, `pb7910_missing_locale_sort_and_use`,
  `pb7911_key_outside_locale_sequence`. -->
