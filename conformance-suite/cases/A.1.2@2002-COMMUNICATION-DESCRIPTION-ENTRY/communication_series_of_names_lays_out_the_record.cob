*>--- conformance-case
*> id: communication_series_of_names_lays_out_the_record
*> rules: [2002-GR-A.1.2.3-24, 2002-GR-A.1.2.3-2, 2002-FMT-A.1.2.1, 2002-SR-A.1.2.2-4]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*>---
*> §2002:A.1.2.3 GR24 and GR2: the second form of the CD, a series of
*> data-names, names the same positions of the record area as the clauses do:
*> date 6, time 8, terminal 12, text length 4, end key 1 and status key 2 of
*> the 33 characters of an input-output CD; queue and sub-queues 12 each, date
*> 6, time 8, source 12, text length 4, end key 1, status key 2 and count 6 of
*> the 87 of an input CD. The records that follow the CD entries redefine the
*> areas.
*> A compiler that gives the names of the series another order or size shows
*> characters of a neighbor.
IDENTIFICATION DIVISION.
PROGRAM-ID. CDSERIES.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E-DATE PIC Z(5)9.
01 E-TIME PIC Z(7)9.
01 E-LEN PIC ZZZ9.
01 E-CNT PIC Z(5)9.
COMMUNICATION SECTION.
CD IO-CD FOR I-O
    M-DATE M-TIME M-TERM M-LEN M-END M-STAT.
01 IO-REC PIC X(33).
CD IN-CD FOR INPUT
    I-Q I-S1 I-S2 I-S3 I-DATE I-TIME I-SRC I-LEN I-END I-STAT I-CNT.
01 IN-REC.
   05 IN-1 PIC X(48).
   05 IN-2 PIC X(39).
PROCEDURE DIVISION.
MAIN-P.
    MOVE "24013112345678TERMINAL-A010042315" TO IO-REC
    MOVE M-DATE TO E-DATE
    MOVE M-TIME TO E-TIME
    MOVE M-LEN TO E-LEN
    DISPLAY E-DATE " " E-TIME " " M-TERM E-LEN " " M-END " " M-STAT
    MOVE "AAAAAAAAAAAaBBBBBBBBBBBbCCCCCCCCCCCcDDDDDDDDDDDd" TO IN-1
    MOVE "12345623456789EEEEEEEEEEEe3456FGg456789" TO IN-2
    DISPLAY I-Q " " I-S1 " " I-S2 " " I-S3
    MOVE I-DATE TO E-DATE
    MOVE I-TIME TO E-TIME
    MOVE I-LEN TO E-LEN
    MOVE I-CNT TO E-CNT
    DISPLAY E-DATE " " E-TIME " " I-SRC " " E-LEN
    DISPLAY I-END " " I-STAT " " E-CNT
    STOP RUN.
