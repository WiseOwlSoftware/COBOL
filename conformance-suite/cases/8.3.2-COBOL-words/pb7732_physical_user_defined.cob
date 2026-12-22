      *>--- conformance-case
      *> id: pb7732_physical_user_defined
      *> rules: [SR-8.3.2.1-1]
      *> accept: [85, 2014, 2023]
      *> source-format: fixed
      *>---
      *> kb/Work PB7732. Only a word on the edition's list of reserved
      *> words is refused as a data-name (§2014:8.3.1.1 rule 1,
      *> §2023:8.3.2.1 rule 1), and PHYSICAL is on none: not in
      *> §1985:IV.8, §2014:8.9 or §2023:8.9, nor in the
      *> context-sensitive words of §2014:8.10 and §2023:8.10. From
      *> COBOL-2014 it is the keyword after argument-1 of LENGTH and
      *> BYTE-LENGTH, which reserves it nowhere else.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7732A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PHYSICAL PIC X(4) VALUE "DISK".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY PHYSICAL
           STOP RUN.
