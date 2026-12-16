## PB5577: VALIDATE builds the VARYING clause, the edited-picture check, GR7c, GR8 and VALIDATE-STATUS

- **VARYING (§2023:13.18.64, §2002:13.16.62).** The validation leg was declined (COBOL1708). Counters are now established for each
  occurrence at each stage, readable in DESTINATION subscripts, DEFAULT identifiers and conditions; a noninteger FROM or BY raises the
  fatal EC-VALIDATE-VARYING and ends the statement. A table identifier-1 is one occurrence of gives its counters that occurrence's
  values (an implementor choice where the standard is silent). SR1 to SR3 are COBOL9097. `BoundReportVaryingRef` became
  `BoundVaryingCounterRef`, and report writer and VALIDATE share `VaryingCounterModel` and `VaryingCounters.Integer`.
