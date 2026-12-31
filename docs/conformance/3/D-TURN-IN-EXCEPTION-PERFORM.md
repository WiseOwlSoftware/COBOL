- **D-TURN-IN-EXCEPTION-PERFORM — a TURN directive inside an exception-checking PERFORM is reported and takes effect.**
  COBOL-2023 forbids it: "A TURN directive shall not be specified within an exception processing PERFORM statement"
  (§2023:7.3.25.3 SR5). It also says what the directive does there: one that turns checking off "will prevent that WHEN phrase
  from being invoked if that exception condition would otherwise have been set to exist" (§2023:14.9.28.4 GR14). Wise Owl
  COBOL warns (COBOL2187) and compiles the directive with the effect of GR14, for the statements that follow it in the
  PERFORM. A statement written before a `TURN ... CHECKING OFF` still reaches its WHEN phrase; one written after it does not.
  The warning tells the programmer that another compiler may refuse the source, and the rule that describes an effect is not
  left without a use.
  <!--maintainers: Pinned by `conformance:wiseowl/cases/7.3.25-TURN/turn_off_inside_an_exception_checking_perform` (the effect
  and the warning) and   `conformance:cases/7.3.25-TURN/pb595_turn_inside_format3_perform` (ON). -->
