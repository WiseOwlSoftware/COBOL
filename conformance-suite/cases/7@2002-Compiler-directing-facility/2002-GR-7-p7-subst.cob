      *>--- conformance-case
      *> id: 2002-GR-7-p7-subst
      *> rules: [2002-GR-7-p7, 2014-GR-7.1-p7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7 p7: "The substitution of compilation-variable values
      *> into constant entries occurs in the text manipulation stage."
      *> §2002:7.1 orders that stage: step 2 processes "b) substitution
      *> of compilation-variable values into constant entries", and only
      *> then step 3 applies "the replacing actions of REPLACE
      *> statements". §2002:13.9.3 GR1: the constant is "as if ... the
      *> text represented by compilation-variable-name-1 were written".
      *> So the REPLACE below finds no CV-NUM left in either entry, and
      *> both constants are 42, CV-NUM's value. A compiler that reads
      *> the variable after REPLACE renamed it displays 7 (CV-OTHER).
      *> The second entry's constant-name is still a text-word REPLACE
      *> reaches: C-TWO is written C-NEW, and C-NEW is 42.
       >>DEFINE CV-NUM AS 42
       >>DEFINE CV-OTHER AS 7
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       REPLACE ==CV-NUM== BY ==CV-OTHER==
               ==C-TWO== BY ==C-NEW==.
       01 C-NUM CONSTANT FROM CV-NUM.
       01 C-TWO CONSTANT FROM CV-NUM.
       PROCEDURE DIVISION.
           IF C-NUM = 42
               DISPLAY "C-NUM IS 42"
           ELSE
               DISPLAY "C-NUM IS NOT 42"
           END-IF
           IF C-NEW = 42
               DISPLAY "C-NEW IS 42"
           ELSE
               DISPLAY "C-NEW IS NOT 42"
           END-IF
           STOP RUN.
