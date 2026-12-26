      *>--- conformance-case
      *> id: type-period-symbol-clause-for-the-argument-only
      *> rules: [GR-8.5.3.1-2, 2014-GR-8.5.3-2, 2002-GR-8.5.3-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the two type
      *>    declarations and the SPECIAL-NAMES paragraph show it"}
      *> control: 2014-GR-8_5_3-2
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1 GR2 (§2014:8.5.3 GR2, §2002:8.5.3 GR2): "Period
      *> picture symbols match if and only if the DECIMAL-POINT IS
      *> COMMA clause is in effect for both or for neither of these
      *> type declarations."
      *> The clause is in effect for the declaration of the calling
      *> program PDM, whose A is the argument, and not for the one of
      *> the called program PDS. So the types differ, and "If either
      *> the formal parameter or the corresponding argument is a
      *> strongly-typed group item, both shall be of the same type"
      *> (§2023:14.8.2.2, §2014:14.8.1.1, §2002:14.7.1.1).
      *> In the control the clause is in effect for both.
      *> Fails if the marked CALL is accepted: a compiler that compares
      *> the character-strings, asks for the clause of the called
      *> program alone, or has the rule for the comma alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDS IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AMT-T TYPEDEF STRONG.
          05 AMT PIC 9.999.
       01 P TYPE AMT-T.
       PROCEDURE DIVISION USING P.
       END PROGRAM PDS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           PROGRAM PDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF STRONG.
          05 AMT PIC 9.999.
       01 A TYPE AMT-T.
       PROCEDURE DIVISION.
           MOVE 1234 TO AMT OF A
<<         CALL PDS USING A
           STOP RUN.
       END PROGRAM PDM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF STRONG.
          05 AMT PIC 9.999.
       LINKAGE SECTION.
       01 P TYPE AMT-T.
       PROCEDURE DIVISION USING P.
           DISPLAY "[" AMT OF P "]"
           GOBACK.
       END PROGRAM PDS.
