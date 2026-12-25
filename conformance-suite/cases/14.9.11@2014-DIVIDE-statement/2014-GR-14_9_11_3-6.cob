      *>--- conformance-case
      *> id: 2014-GR-14_9_11_3-6
      *> rules: [2014-GR-14.9.11.3-6, 2002-GR-14.8.11.3-6,
      *>    GR-14.9.12.4-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.11.3 GR6 (§2002:14.8.11.3 GR6, §2023:14.9.12.4
      *> GR6), FORMATS 4 AND 5: "The initial evaluation is determining
      *> the divisor and determining the dividend." The quotient is
      *> stored after that and the remainder calculated last, so the
      *> remainder of 17 / 3 is 2 also where the quotient, 5, has been
      *> stored in the divisor or in the dividend.
      *> Fails if the divisor (17 - 5 * 5) or the dividend (5 - 5 * 3)
      *> is read again after the quotient was stored in it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVGR6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 3.
       01 B PIC 99 VALUE 17.
       01 C PIC 99.
       01 R PIC 99.
       01 AE PIC Z9.
       01 BE PIC Z9.
       01 CE PIC Z9.
       01 RE PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A INTO B GIVING A REMAINDER R
           MOVE A TO AE
           MOVE B TO BE
           MOVE R TO RE
           DISPLAY AE "," BE "," RE
           MOVE 3 TO A
           DIVIDE A INTO B GIVING B REMAINDER R
           MOVE A TO AE
           MOVE B TO BE
           MOVE R TO RE
           DISPLAY AE "," BE "," RE
           MOVE 17 TO B
           DIVIDE B BY A GIVING A REMAINDER R
           MOVE A TO AE
           MOVE B TO BE
           MOVE R TO RE
           DISPLAY AE "," BE "," RE
           MOVE 3 TO A
           DIVIDE B BY A GIVING B REMAINDER R
           MOVE A TO AE
           MOVE B TO BE
           MOVE R TO RE
           DISPLAY AE "," BE "," RE
           STOP RUN.
