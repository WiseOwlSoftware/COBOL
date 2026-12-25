*>--- conformance-case
*> id: pb10-inspect-fn-replacing-control
*> rules: [SR-8.4.3.2.3-1, 2014-SR-8.4.2.2.2-1,
*>    2002-SR-8.4.2.2.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb10-inspect-fn-replacing:
*> the statement replaces characters of a data item.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB10INSPC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-X PIC X(11) VALUE "hello world".
01 N PIC 9(3) VALUE 0.
PROCEDURE DIVISION.
MAIN.
    INSPECT WS-X REPLACING ALL "o" BY "0"
    DISPLAY WS-X
    STOP RUN.
