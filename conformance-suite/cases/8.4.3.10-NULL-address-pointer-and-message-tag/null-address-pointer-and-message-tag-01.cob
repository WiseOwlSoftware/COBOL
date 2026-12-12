      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1427-null-string-inspect-length
      *> rules: [SR-8.4.3.10.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB1427 - the predefined NULL is written in operand
      *> positions 8.4.3.10.3 SR1 does not list: a STRING sender, an
      *> INSPECT operand, an intrinsic-function argument and a relation
      *> with no data-item operand for NULL to be associated with.
      *> RULE (8.4.3.10.3 SR1): "This item may be used only in the
      *> following cases, depending upon the associated data item's
      *> class" - a) pointer: "only as a sending operand in an
      *> INITIALIZE or a SET statement; as an argument in a program-
      *> prototype format CALL statement, a function-prototype format
      *> function activation, or a method invocation; or in a pointer-
      *> or-object-reference relation condition". An intrinsic function
      *> is not a function-prototype (8.4.3.2.2 names them apart).
      *> cite.py --check 8.4.3.10.3 "This item may be used only in the
      *>   following cases" -> OK 1)
      *> Before the fix each statement compiled and ran NULL as
      *> LOW-VALUE: STRING stored a NUL character, INSPECT tallied
      *> against it, FUNCTION LENGTH(NULL) answered 1, and NULL = NULL
      *> crashed the code generator. Each is COBOL2576 now.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1427N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WX PIC X(4) VALUE "ABCD".
       01 WT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           STRING NULL DELIMITED BY SIZE INTO WX
           INSPECT WX TALLYING WT FOR ALL NULL
           COMPUTE WT = FUNCTION LENGTH(NULL)
           IF NULL = NULL DISPLAY "EQ".
           STOP RUN.
      *>--- test
      *> id: pb5802-assign-to-null-2002
      *> rules: [SR-8.4.3.10.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5802, PB6074 - the 2002-and-later LEG of ASSIGN TO NULL (the 85 leg is pb5802-assign-to-null-85). From COBOL-2002
      *> NULL is the reserved predefined address of class pointer (§2002:8.4.2.10), which "may be used only as a sending operand in
      *> an INITIALIZE or a SET statement" and in the other places that rule lists (§2002:8.4.2.10.2 SR1, cite.py: OK); the
      *> ASSIGN clause is none of them, and literal-1 there shall be an alphanumeric literal (§2023:12.4.5.2 SR4). The program is
      *> refused with COBOL2576 at 2002, 2014 and 2023. The leg fails if a compiler takes NULL for the file's implementor-name,
      *> as COBOL-85 does (§1985:VII.2.3.3 SR3), once the word is reserved.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5802B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO NULL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
