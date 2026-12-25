      *>--- conformance-case
      *> id: same-position-with-another-length-is-another-type
      *> rules: [GR-8.5.3.1-p5, 2014-GR-8.5.3-p5, 2002-GR-8.5.3-p5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The type declaration and the MOVE are in the source text"}
      *> control: same-position-with-another-length-is-another-type-control
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1 p5 (§2014:8.5.3, §2002:8.5.3): two typed items are
      *> of the same type when "The items are described as subordinate
      *> items in equivalent type declarations, starting at the same
      *> relative byte position and having the same length in bytes."
      *> §2023:14.9.25.3 SR2 (§2014:14.9.24.2 SR2, §2002:14.8.24.2 SR2):
      *> if the receiver references a strongly-typed group item, the
      *> sender shall "be described as a group item of the same type." G1
      *> and G1A start at the same relative byte position, and G1A has 2
      *> bytes where G1 has 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OTHLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  G1.
               10  G1A.
                   15  X1 PIC X(2).
               10  X2 PIC X(2).
           05  G2.
               10  X3 PIC X(4).
       01  N1 TYPE T.
       01  N2 TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO X1 OF N1.
           MOVE "CD" TO X2 OF N1.
           MOVE "WX" TO X1 OF N2.
           MOVE "YZ" TO X2 OF N2.
           MOVE "1234" TO X3 OF N2.
<<         MOVE G1 OF N1 TO G1A OF N2.
           DISPLAY X1 OF N2 X2 OF N2 X3 OF N2.
           STOP RUN.
