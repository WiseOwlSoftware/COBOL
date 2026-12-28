- **D-B3 — the usage of a boolean literal is DISPLAY, so a MOVE of one to a group deposits its '0'/'1' characters**.
 A MOVE to an alphanumeric group is §2023:14.9.25.4 GR4's "alphanumeric to alphanumeric elementary
  move, except that there is no conversion of data from one form of internal representation to another", so the
  sender's representation, and therefore its usage, decides the bytes deposited. A boolean *function* has a stated
  usage — §2023:15.2 GR2 "Boolean functions have an implicit usage bit", §2023:15.13.4 RV1 "a boolean item of usage bit" — and so
  does a national literal (§2023:8.3.3.5.4 GR3a, "usage NATIONAL"), so each deposits its own representation (packed bits,
  UTF-16BE pairs: `MOVE FUNCTION BOOLEAN-OF-INTEGER(102 8) TO G` deposits the one byte X"66"). A boolean *literal* has no
  stated usage: §2023:8.3.3.4.4 GR3 gives only its value, "the sequence of occurrences of boolean-character-1". Wise Owl
  COBOL reads it as what it is written with, the characters '0' and '1' "from the computer's coded character set"
  (§2023:8.3.3.4.3 SR2): usage DISPLAY, one byte a position, so `MOVE B"01100110" TO G` deposits the eight characters
  01100110. That is also the usage a boolean literal has as the argument of a function
  (CONCAT accepts one where it requires usage display) <!-- maintainers: `OperandUsage.StaticUsageOf` -->, and the same usage a boolean
  item written without USAGE BIT has (§2023:13.18.60.4 GR7); the alternative, packing the literal as bits, would make one
  literal two usages. A zero-length boolean literal is not affected: GR3 makes it the figurative ZERO before the sender
  is asked. GnuCOBOL 3.2 gives no guidance: it reads `B"..."` as a binary numeric literal, not as a boolean literal (the MOVE above deposits `102`), so the
  choice rests on the standard's description of the literal. CONVERT with the source format ANY reads the same storage (§2023:15.19.3 AR7, §2023:15.19.4 RV2): `FUNCTION CONVERT(B"101" ANY ANUM
  HEX)` is 313031, and so is a boolean expression of several operands (`B1 B-AND B2`), for which §2023:8.8.2 states no usage, while a
  boolean function's value and a USAGE BIT item give the packed byte A0 <!-- maintainers: `conformance:cases/15.19-CONVERT-function/pb7986_convert_any_function_storage`, `conformance:wiseowl/cases/15.19-CONVERT-function/pb7986_convert_any_value_storage` -->.
  The bytes are the same for every group move: a MOVE, an implicit MOVE such as WRITE FROM, and a BY CONTENT argument of a
  CALL or INVOKE that fills a group formal parameter, also where the activating element cannot see the formal parameter (a CALL that
  names no prototype, or one whose program is located at run time). A national literal is of usage national there too.
  <!-- maintainers: Written once, in `StorageImage.GroupMoveSender`, which every group-move sender channel (MOVE, an
  implicit MOVE such as WRITE FROM, a CALL / INVOKE argument into a group formal) reads - directly where the formal is
  known to the activating element, and through the argument's second alphabet where it is not: a
  Format-1 CALL, or a CALL located at run time, cannot see the formal, so it states a BY CONTENT argument's `Sending`
  with its characters (what an elementary formal reads) and, for a sender of usage national or bit,
  its representation (`MoveSending.StorageImage`, produced by `StorageImage.IfDiffers` / `StorageImage.Converter`
  from the same codec), which a plain-group formal's record is filled from (`CobolArgAdapt.Text`); an INVOKE literal
  crosses as the bound literal, its category kept (`BoundInvokeArg.StringLiteral`), so a national literal is usage
  national there too. Witnessed by `conformance:wiseowl/cases/14.9.25-MOVE/pb3562_boolean_literal_group_move` and
  `conformance:cases/14.2-Procedure-division-structure/pb3587_content_group_formal_usage_values`. -->
