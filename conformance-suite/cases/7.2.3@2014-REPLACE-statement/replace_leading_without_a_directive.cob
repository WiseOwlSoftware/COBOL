      *>--- conformance-case
      *> id: replace_leading_without_a_directive
      *> rules: [2014-SR-7.2.3.2-10, SR-7.2.4.3-10, 2002-SR-7.1.3.2-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR10 (§2014:7.2.3.2 SR10, §2002:7.1.3.2 SR11):
      *> "Compiler directive lines shall not be specified within
      *> pseudo-text-1, pseudo-text-2, partial-word-1, or
      *> partial-word-2." The LEADING phrase without a directive line:
      *> AB-VAL becomes CD-VAL.
      *> The control of 2014-SR-7_2_3_2-10-2 and 2014-SR-7_2_3_2-10-3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AB-VAL PIC X(3) VALUE "ONE".
       01 CD-VAL PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       REPLACE LEADING ==AB-== BY ==CD-==.
           DISPLAY AB-VAL.
           STOP RUN.
