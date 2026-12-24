      *>--- conformance-case
      *> id: alphanumeric_group_is_treated_as_display
      *> rules: [GR-8.5.2.1-p3]
      *> accept: {from: 2023}
      *> requires: [A.3-15]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.2.1: "An alphanumeric group item is treated as
      *> though it had a usage of display." G and H hold a binary item.
      *> INSPECT takes only items of usage display or national
      *> (§2023:14.9.22.3 SR1), and here it takes the group: it counts
      *> 2 "A", for the first three characters of G are those of A and
      *> the binary zero holds none. MOVE of G to H copies the
      *> characters without conversion (§2023:14.9.25.4 GR4), so the
      *> number in H is that in G.
      *> Fails if a group with a binary item is refused in one of these
      *> places, or its content is converted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BGRPD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X(3).
           05  N PIC 9(4) USAGE BINARY.
       01  H.
           05  B PIC X(3).
           05  M PIC 9(4) USAGE BINARY.
       01  CNT PIC 9(2) VALUE 0.
       01  E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABA" TO A
           MOVE 0 TO N
           INSPECT G TALLYING CNT FOR ALL "A"
           MOVE CNT TO E
           DISPLAY E
           MOVE 1234 TO N
           MOVE G TO H
           MOVE M TO E
           DISPLAY B E
           STOP RUN.
