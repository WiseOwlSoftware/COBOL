- **D-CALLV — the USING phrase of a CALL that names no program prototype takes no vendor spelling, under `--permissive` either**. `--compat gnucobol` accepts them with a warning, a literal, BY VALUE, OMITTED and a
  function-identifier (section 3.14, `call-argument-literal`, `call-by-value`, `call-argument-omitted` and `call-argument-function`); this entry says what holds without it. The general format prints `[ BY REFERENCE ] { identifier-2 } …` and `BY CONTENT { identifier-2 } …` and nothing else
  (§2023:14.9.4.2 Format 1; Formats 1 and 2 of §2014:14.9.4.1 and §2002:14.8.4.1; both formats of §1985:X.5.2.2). BY VALUE, OMITTED, and a literal or
  expression argument, written after BY CONTENT or bare, belong to the program-prototype CALL (§2023:14.9.4.2 Format 2; Format 3 of §2014:14.9.4.1 and
  §2002:14.8.4.1). A CALL that names no prototype and writes one is refused, with the same error with and without `--permissive`: **COBOL9500** from 2002 on, and at
  `--std 85`, which has no program-prototype CALL, the **COBOL0900** of the construct COBOL-85 lacks (`call-by-value-2002`, `omitted-arguments-2002`,
  `call-literal-expression-argument-2002`). **A function-identifier** alone (`BY CONTENT FUNCTION UPPER-CASE (X)`, the word FUNCTION written or omitted) is
  identifier-2 (§2023:14.9.4.4 GR8), which "shall reference an address-identifier or a data item defined in the file, working-storage, local-storage, or
  linkage section" (§2023:14.9.4.3 SR3, §2014:14.9.4.2 SR3; §2002:14.8.4.2 SR3 has the communication section too), while a function-identifier "references a
  temporary data item" (§2023:8.4.3.2.4 GR1): **COBOL1677** in both modes, and at 85, where §1985:X.5.2.3 SR4 forbids it in words, COBOL0900. An inline method
  invocation, SELF, EXCEPTION-OBJECT and a report or LINAGE counter break the same rule. **Porting.** GnuCOBOL accepts these spellings
  but an OMITTED that a BY CONTENT phrase carries over, and IBM Enterprise COBOL and Micro Focus accept BY VALUE, a BY CONTENT literal and OMITTED. From
  2002 on, the standard form names the prototype: `CALL "S" AS NESTED USING …` for a contained program, or `PROGRAM S` in the REPOSITORY paragraph and
  `CALL S USING …`. At 85, move the value to a data item and pass that. <!-- maintainers: Implemented once, in `CallArgumentSpellings.Format2OnlySpellingOf` (which spellings),
  `CallArgumentSpellings.Format1Narrowing` (the report) and `CallOperandScreens.ScreenNoSection` (SR3); pinned by `conformance-test:FormatOneVendorCallPermissiveTests`,
  `conformance:cases/14.9.4-CALL/pb3996-call-format1-omitted-*` and `conformance:cases/14.9.4-CALL/pb8227-*`. -->
