      *>--- conformance-case
      *> id: 2014-GR-14_9_11_3-5
      *> rules: [2014-GR-14.9.11.3-5, 2002-GR-14.8.11.3-5,
      *>    GR-14.9.12.4-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.11.3 GR5 (§2002:14.8.11.3 GR5, §2023:14.9.12.4
      *> GR5), FORMATS 2 AND 3: "The initial evaluation is determining
      *> the divisor and determining the dividend." The quotient is
      *> then stored in each identifier-3. So a receiving item that is
      *> also the dividend or the divisor does not change what the next
      *> one receives: 17 / 3 is 5 in both, each time. Format 2 stores
      *> first in the dividend, format 3 first in the divisor and then
      *> first in the dividend.
      *> Fails if an operand is read again for the second receiving
      *> item (5 / 3 is 1, 17 / 5 is 3) or only the first is stored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVGR5.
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
           DIVIDE A INTO B GIVING B C
           MOVE A TO AE
           MOVE B TO BE
           MOVE C TO CE
           DISPLAY AE "," BE "," CE
           MOVE 17 TO B
           DIVIDE B BY A GIVING A C
           MOVE A TO AE
           MOVE B TO BE
           MOVE C TO CE
           DISPLAY AE "," BE "," CE
           MOVE 3 TO A
           DIVIDE B BY A GIVING B C
           MOVE A TO AE
           MOVE B TO BE
           MOVE C TO CE
           DISPLAY AE "," BE "," CE
           STOP RUN.
