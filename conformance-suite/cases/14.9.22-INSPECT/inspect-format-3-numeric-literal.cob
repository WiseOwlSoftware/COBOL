      *>--- conformance-case
      *> id: inspect-format-3-numeric-literal
      *> rules: [1985-SR-VI.6.18.3-3, 2002-SR-14.8.21.2-3,
      *>    2014-SR-14.9.21.2-3, SR-14.9.22.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-format-3-numeric-literal-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.3 SR3, §2014:14.9.21.2 SR3 and §2002:14.8.21.2
      *> SR3: "Each literal shall be an alphanumeric, boolean, or
      *> national literal"; §1985:VI.6.18.3 SR3: "Each literal must be
      *> a nonnumeric literal".
      *> The statement has format 3, TALLYING and REPLACING together,
      *> and literal-3 is numeric. Fails if the marked line is
      *> accepted in silence, as by a compiler that checks the
      *> literals of formats 1, 2 and 4 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSF3NL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(4) VALUE "1212".
       01 C1 PIC 9 VALUE 0.
       01 CE PIC Z.
       PROCEDURE DIVISION.
       MAIN-P.
<<         INSPECT Y TALLYING C1 FOR ALL "1" REPLACING ALL "1" BY 3.
           MOVE C1 TO CE.
           DISPLAY Y " " CE.
           STOP RUN.
