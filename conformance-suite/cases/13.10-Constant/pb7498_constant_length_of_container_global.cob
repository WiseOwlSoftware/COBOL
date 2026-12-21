      *>--- conformance-case
      *> id: pb7498_constant_length_of_container_global
      *> rules: [GR-13.10.4-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7498 - a constant entry of a contained program measures
      *> a GLOBAL item of its container.
      *>   cite.py: OK  §2002:13.9.3 GR6 / §2023:13.10.4 GR6 "the value
      *>   of constant-name-1 is determined as specified in the LENGTH
      *>   intrinsic function"
      *>   cite.py: OK  §2002:8.4.5.1 p2 / §2023:8.4.6.2.1 p2 "A global
      *>   name may be referenced in the source element in which it is
      *>   declared or in any source elements that are directly or
      *>   indirectly contained within that source element."
      *> C-LEN-N measures CW-NAME (5), C-LEN-B the subordinate CW-B of
      *> the GLOBAL group CW-G (7); C-LEN-H names CW-HID, which INNER
      *> declares after the constant as PIC X(2), and that nearer
      *> declaration is the item referenced (§2023:8.4.6.2.1 GR3), so 2.
      *> W2's PICTURE reads C-LEN-N while the section walk binds it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7498.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CW-NAME         PIC X(5) VALUE "ABCDE" GLOBAL.
       01  CW-G GLOBAL.
           05  CW-B        PIC X(7).
       01  CW-HID          PIC X(9) GLOBAL.
       PROCEDURE DIVISION.
           CALL "INNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-LEN-N CONSTANT AS LENGTH OF CW-NAME.
       01  C-LEN-B CONSTANT AS LENGTH OF CW-B OF CW-G.
       01  C-LEN-H CONSTANT AS LENGTH OF CW-HID.
       01  W2              PIC X(C-LEN-N).
       01  CW-HID          PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY C-LEN-N
           DISPLAY C-LEN-B
           DISPLAY C-LEN-H
           DISPLAY FUNCTION LENGTH(W2)
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM P7498.
