      *>--- conformance-case
      *> id: pb8240_many_all_literals
      *> rules: [GR-8.3.3.6.4-2, 1985-GR-IV.4.2.2.2.3-L2.1,
      *>    2002-GR-8.3.1.2.5.3-2, 2014-GR-8.3.1.2.5.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8240. Fifty items of 200,000 character
      *> positions, each with its own ALL literal in the VALUE
      *> clause: no item is long, and their 10,000,000 characters
      *> together are more than the text constants of one .NET
      *> assembly hold. Each literal is repeated to its item
      *> (§2023:8.3.3.6.4 GR2); it has four characters, so the last
      *> four positions hold it whole.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8240C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-01 PIC X(200000) VALUE ALL "K001".
       01 W-02 PIC X(200000) VALUE ALL "K002".
       01 W-03 PIC X(200000) VALUE ALL "K003".
       01 W-04 PIC X(200000) VALUE ALL "K004".
       01 W-05 PIC X(200000) VALUE ALL "K005".
       01 W-06 PIC X(200000) VALUE ALL "K006".
       01 W-07 PIC X(200000) VALUE ALL "K007".
       01 W-08 PIC X(200000) VALUE ALL "K008".
       01 W-09 PIC X(200000) VALUE ALL "K009".
       01 W-10 PIC X(200000) VALUE ALL "K010".
       01 W-11 PIC X(200000) VALUE ALL "K011".
       01 W-12 PIC X(200000) VALUE ALL "K012".
       01 W-13 PIC X(200000) VALUE ALL "K013".
       01 W-14 PIC X(200000) VALUE ALL "K014".
       01 W-15 PIC X(200000) VALUE ALL "K015".
       01 W-16 PIC X(200000) VALUE ALL "K016".
       01 W-17 PIC X(200000) VALUE ALL "K017".
       01 W-18 PIC X(200000) VALUE ALL "K018".
       01 W-19 PIC X(200000) VALUE ALL "K019".
       01 W-20 PIC X(200000) VALUE ALL "K020".
       01 W-21 PIC X(200000) VALUE ALL "K021".
       01 W-22 PIC X(200000) VALUE ALL "K022".
       01 W-23 PIC X(200000) VALUE ALL "K023".
       01 W-24 PIC X(200000) VALUE ALL "K024".
       01 W-25 PIC X(200000) VALUE ALL "K025".
       01 W-26 PIC X(200000) VALUE ALL "K026".
       01 W-27 PIC X(200000) VALUE ALL "K027".
       01 W-28 PIC X(200000) VALUE ALL "K028".
       01 W-29 PIC X(200000) VALUE ALL "K029".
       01 W-30 PIC X(200000) VALUE ALL "K030".
       01 W-31 PIC X(200000) VALUE ALL "K031".
       01 W-32 PIC X(200000) VALUE ALL "K032".
       01 W-33 PIC X(200000) VALUE ALL "K033".
       01 W-34 PIC X(200000) VALUE ALL "K034".
       01 W-35 PIC X(200000) VALUE ALL "K035".
       01 W-36 PIC X(200000) VALUE ALL "K036".
       01 W-37 PIC X(200000) VALUE ALL "K037".
       01 W-38 PIC X(200000) VALUE ALL "K038".
       01 W-39 PIC X(200000) VALUE ALL "K039".
       01 W-40 PIC X(200000) VALUE ALL "K040".
       01 W-41 PIC X(200000) VALUE ALL "K041".
       01 W-42 PIC X(200000) VALUE ALL "K042".
       01 W-43 PIC X(200000) VALUE ALL "K043".
       01 W-44 PIC X(200000) VALUE ALL "K044".
       01 W-45 PIC X(200000) VALUE ALL "K045".
       01 W-46 PIC X(200000) VALUE ALL "K046".
       01 W-47 PIC X(200000) VALUE ALL "K047".
       01 W-48 PIC X(200000) VALUE ALL "K048".
       01 W-49 PIC X(200000) VALUE ALL "K049".
       01 W-50 PIC X(200000) VALUE ALL "K050".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-01 (1:5) " " W-01 (199997:4).
           DISPLAY W-25 (1:5) " " W-25 (199997:4).
           DISPLAY W-50 (1:5) " " W-50 (199997:4).
           STOP RUN.
