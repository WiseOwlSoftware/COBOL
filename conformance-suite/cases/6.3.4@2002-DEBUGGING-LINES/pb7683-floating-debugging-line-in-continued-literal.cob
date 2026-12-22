*>--- conformance-case
*> id: pb7683-floating-debugging-line-in-continued-literal
*> rules: [2002-GR-6.3.4-p3]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7683 - free form: a floating debugging line between the parts of a continued literal, without WITH
*> DEBUGGING MODE. §2002:6.3.4 p3 gives a debugging line the characteristics of a comment line "After all COPY and
*> REPLACE statements have been processed", and the parts of a literal are joined before that (§2002:6.4 p1), when only
*> "Comment lines and blank lines may be interspersed among lines containing the parts of a literal" (§2002:6.3.1 p4).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7683F.
PROCEDURE DIVISION.
    DISPLAY "ABC"-
  >>D DISPLAY "X"
    "DEF"
    STOP RUN.
