---
title: The communication facility
description: The COMMUNICATION SECTION of COBOL 1985 and 2002, the message control system Wise Owl COBOL provides, and the mcs.json file that defines its queues and destinations.
sidebar:
  order: 8
---

COBOL 1985 and COBOL 2002 define a communication facility: a `COMMUNICATION SECTION` with CD entries, and the statements
`ACCEPT cd-name MESSAGE COUNT`, `ENABLE`, `DISABLE`, `PURGE`, `RECEIVE` and `SEND`. Wise Owl COBOL compiles them at `--std 85` and
`--std 2002`. COBOL-85 makes only the `KEY` phrase of `ENABLE` and `DISABLE` obsolete (Appendix C, paragraph 1, items 11 and
12), so at `--std 85` that phrase alone draws the obsolete-element warning COBOL0903 and the rest of the facility compiles with
no warning. COBOL 2002 makes the whole facility obsolete (Annex G.2, item 1), so at `--std 2002` each element draws COBOL0903; the `KEY` phrase is not in COBOL 2002, and
there it is the error COBOL0902.
COBOL 2014 removed the facility, so from `--std 2014` each is COBOL0902 (a warning under `--permissive`, and the program still
runs). The `RECEIVE` and `SEND` of COBOL 2023 are a different facility, the asynchronous messaging facility, described in the last section of this page.

## The message control system

The standard's statements talk to a message control system (MCS). Wise Owl COBOL's runtime is one. It keeps its files in one directory,
the environment variable `WISEOWL_COBOL_MCS`, or the current directory when that is unset:

| File | What it is |
|---|---|
| `mcs.json` | Your definitions: the symbolic names of the queues, sources, destinations and terminals |
| `mcs.store` | The MCS's store: the messages it holds and which paths are enabled. A changed `mcs.json` is read in by the next run unit: an endpoint it still names keeps its enabled state and its messages, a new one starts as defined, and one it does not name is dropped with its messages. To start again from your definitions, run `cobol mcs reset`; to see what the store holds, `cobol mcs status` ([The cobol command](../command-line/#mcs)) |
| `<name>.out` | A destination's or terminal's device: each complete message, one per line |

With no `mcs.json`, every symbolic name is unknown: the statements run and their status keys say so (20 or 21).

```json title="mcs.json"
{
  "queues": [
    { "name": "ORDERS", "messages": [ "A SEEDED MESSAGE" ],
      "subQueues": [ { "name": "URGENT" } ] }
  ],
  "sources": [ { "name": "TERMINAL1" } ],
  "destinations": [
    { "name": "ECHO", "deliverTo": "ORDERS/URGENT", "source": "TERMINAL1" },
    { "name": "PRINTER" }
  ],
  "terminals": [ { "name": "DESK1" } ]
}
```

Every member but `name` is optional. A name is 1 to 12 characters and must be usable as a file name on every host, because a destination's or terminal's `.out` file is named after it: it holds none of the characters `\ / : * ? " < > |` or a control character, and it is not a Windows device name (`CON`, `NUL`, `COM1`, `LPT1` and the rest, in any case, with or without an extension or trailing spaces). Two names that would share one `.out` file make it unusable as well: a destination with no `deliverTo` and a terminal, or two such destinations or two terminals, whose names are the same or differ only in case (`PRINTER` and `printer`, or a terminal `DESK1` and a destination `DESK1`), on every host. A name that breaks any rule makes `mcs.json` unusable: every communication statement answers status 91 and takes no action. `enabled` (default `true`) is a path's starting state. `key` is the
password the COBOL 1985 `WITH KEY` phrase is checked against. `messages` enter once, when the MCS first answers, as a string or as
`{ "segments": [...], "group": true, "source": "...", "date": "YYMMDD", "time": "HHMMSSTT" }`. `capacity` bounds a destination's waiting
messages. `deliverTo` makes a destination feed a queue path or `terminal:<name>`, which is how one run unit sends to another; any other
destination writes to its `.out` file.

### A program that takes a message and passes it on

This program takes the first message of the queue `ORDERS` and sends it to the destination `PRINTER`. It is COBOL 1985:

```cobol title="takeordr.cob" edition=85 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TAKEORDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ORDER-TEXT      PIC X(20).
       COMMUNICATION SECTION.
       CD  ORDER-QUEUE FOR INPUT
           SYMBOLIC QUEUE IS QUEUE-NAME
           TEXT LENGTH IS ORDER-LENGTH
           STATUS KEY IS QUEUE-STATUS
           MESSAGE COUNT IS ORDER-COUNT.
       CD  REPLY-LINE FOR OUTPUT
           DESTINATION COUNT IS REPLY-COUNT
           TEXT LENGTH IS REPLY-LENGTH
           STATUS KEY IS REPLY-STATUS
           SYMBOLIC DESTINATION IS REPLY-NAME.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE "ORDERS" TO QUEUE-NAME.
           ACCEPT ORDER-QUEUE MESSAGE COUNT.
           DISPLAY "waiting: " ORDER-COUNT.
           RECEIVE ORDER-QUEUE MESSAGE INTO ORDER-TEXT
               NO DATA MOVE "nothing" TO ORDER-TEXT.
           DISPLAY "received: " ORDER-TEXT " status " QUEUE-STATUS.
           MOVE 1 TO REPLY-COUNT.
           MOVE "PRINTER" TO REPLY-NAME.
           MOVE 16 TO REPLY-LENGTH.
           SEND REPLY-LINE FROM ORDER-TEXT WITH EMI.
           DISPLAY "sent: status " REPLY-STATUS.
           STOP RUN.
```

```bash
cobol takeordr.cob --std 85 --run
```

With the `mcs.json` above in the current directory it prints:

```text title="Output"
waiting: 000001
received: A SEEDED MESSAGE     status 00
sent: status 00
```

The message is then a line of the file `PRINTER.out`. A second run finds the queue empty and prints `received: nothing`, because the queue's
own message entered the store once; `cobol mcs reset` starts again.

### A program that the message control system starts

A process that starts a program on the MCS's behalf sets `WISEOWL_COBOL_MCS_SCHEDULED` to the queue's levels, separated by `/`, or the
terminal's name; a CD with the `INITIAL` clause then holds those names when the program starts.

A `RECEIVE` without `NO DATA` that finds no message waits, and the run unit that sends one wakes it. The wake-up travels over a socket in a
directory of the user's own (`$XDG_RUNTIME_DIR` or `/tmp` on Linux and macOS, the temporary directory on Windows). A receiver that gets no wake-up looks for a message again
after 30 seconds, so a run unit that has no socket still receives, only later; `WISEOWL_COBOL_MCS_BACKSTOP` sets that interval.

## Status keys

Table A.1 of the COBOL 2002 standard gives the status key values. Wise Owl COBOL adds two of the `9x` values it leaves to the implementor: `91`, the
`mcs.json` file cannot be used, and `92`, the host refuses the MCS's files or cannot lock them (a file system with no usable locks, such as some network file systems, cannot carry a store that two run units share, and the MCS never runs unlocked). Status `91` and `92` take no action, so a program can repeat the statement and it takes effect once.
A third, `93`, means the store refused the statement and the MCS cannot tell whether it took effect: the CD's area changes only in its status key, and a program that repeats the statement can deliver a message twice. At COBOL 1985, status `40` reports a wrong `KEY`.

Section 3.3 of the conformance statement records every determination.

## Message tags (COBOL 2023)

COBOL 2023 describes an asynchronous messaging facility whose statements, `SEND` and `RECEIVE`, exchange messages between run units and name
each party with a message tag. Wise Owl COBOL provides the message-tag data item at `--std 2023`: describe it with `USAGE MESSAGE-TAG`
(the `USAGE IS` words are optional), at level 1 or inside a type declaration that has the `STRONG` phrase.

```cobol title="tags.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TAGS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REPLY-TAG USAGE MESSAGE-TAG.
       01 NOTE-TAG  USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
           SET NOTE-TAG TO NULL
           SET REPLY-TAG TO NOTE-TAG
           IF REPLY-TAG = NULL
               DISPLAY "no party yet"
           END-IF
           INITIALIZE REPLY-TAG
           DISPLAY FUNCTION BYTE-LENGTH(REPLY-TAG)
           STOP RUN.
```

```text title="Output"
no party yet
8
```

A message tag starts as `NULL`. `SET tag TO NULL` and `SET tag TO other-tag` set the tag named first. A relation condition compares two tags,
or a tag and `NULL`, for equality only (`=`, `NOT =`, `<>`, `IS [NOT] EQUAL TO`): two tags are equal when both are `NULL` or they name the
same message server or the same requestor. `INITIALIZE` sets a tag to `NULL`, and `INITIALIZE g REPLACING MESSAGE-TAG DATA BY other-tag` copies one.
A tag passes to a program `BY REFERENCE` or `BY CONTENT`, and a `PROCEDURE DIVISION USING BY VALUE` formal may be one; a `CALL` cannot pass one
`BY VALUE`. A message tag takes no `PICTURE` or `VALUE` clause, and it cannot be moved, displayed, accepted, added to or compared in order.
`FUNCTION BYTE-LENGTH` of a tag is 8. Section 7 of the conformance statement records the representation (item 212) and how Format 17 of `SET` is read (D-SET17).

## Asynchronous messaging (COBOL 2023)

`SEND` and `RECEIVE` exchange messages between run units of one user on one machine, with no broker: each run unit holds its messages in memory and the run units
talk directly over `AF_UNIX` stream sockets. A run unit that answers requests is a **server**. It serves a name when it is started with
`WISEOWL_COBOL_MCS_SERVER=<name>`; the name is compared without regard to case and trailing spaces. Run units share one message control system when they name
the same directory in `WISEOWL_COBOL_MCS` (default: the current directory).

A server need not be running before the first request: the `servers` member of the MCS directory's `mcs.json` defines servers by name, and a `SEND` that finds no live
server of a defined name with a `start` command runs the command and sends once the server is up.

```json title="mcs.json"
{ "servers": [ { "name": "BALANCE", "start": ["dotnet", "balance.dll"], "maxLength": 4096 } ] }
```

`name` is compared as a server name is. `start` is a command line (`"dotnet balance.dll"`, a double quote groups) or an array of the program and its arguments; it runs in the MCS
directory with `WISEOWL_COBOL_MCS`, `WISEOWL_COBOL_MCS_SERVER` (the name), `WISEOWL_COBOL_MCS_NOTIFY` and `WISEOWL_COBOL_MCS_LOG` set, and a compiled COBOL program that
reads them serves the name and writes its output to the log, `servers/<name>.<run id>.log` in the MCS directory. Two requestors that find the name unserved start it once.
`maxLength` is the longest message the server allows (`EC-MCS-MESSAGE-LENGTH` for a longer one). A command that ends before its server is up, a command that cannot be
started, and an `mcs.json` whose `servers` member is of the wrong shape are `EC-MCS-IMP`.

This server answers one request:

```cobol title="balance.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BALANCE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REQUEST-REC   PIC X(20).
       01  REQUEST-LEN   PIC 9(4).
       01  REPLY-REC     PIC X(20).
       01  ANY-TAG       USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
      *>   ANY-TAG holds NULL: take a request from any requestor.
           RECEIVE ANY-TAG GIVING REQUEST-REC REQUEST-LEN
           END-RECEIVE
           STRING "balance of " REQUEST-REC (1:4) ": 250" DELIMITED SIZE
               INTO REPLY-REC
      *>   ANY-TAG now names the requestor.
           SEND TO ANY-TAG FROM REPLY-REC
           END-SEND
           STOP RUN.
```

This requestor asks it for a balance. The TURN directive lets `FUNCTION EXCEPTION-STATUS` name the condition when there is no server:

```cobol title="askbal.cob" edition=2023 format=fixed
       >>TURN EC-MCS CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASKBAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REQUEST-REC   PIC X(20) VALUE "4711".
       01  REPLY-REC     PIC X(20).
       01  REPLY-LEN     PIC 9(4).
       01  SERVER-TAG    USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
           SEND TO "BALANCE" FROM REQUEST-REC RETURNING SERVER-TAG
               ON EXCEPTION
                   DISPLAY "no server: " FUNCTION EXCEPTION-STATUS
                   STOP RUN WITH ERROR STATUS 1
           END-SEND
           RECEIVE SERVER-TAG GIVING REPLY-REC REPLY-LEN
               ON EXCEPTION
                   DISPLAY "no reply: " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION
                   DISPLAY REPLY-REC " length " REPLY-LEN
           END-RECEIVE
           STOP RUN.
```

Compile both in the directory that holds the `mcs.json` above, and run the requestor. Its `SEND` starts the server:

```bash
cobol balance.cob
cobol askbal.cob
dotnet askbal.dll
```

```text title="Output"
balance of 4711: 250 length 0020
```

Without the `mcs.json` it prints `no server: EC-MCS-NO-SERVER` and ends with exit status 1.

A `SEND` waits until a server takes the message, then sets the tag after `RETURNING` to the server's. A `RECEIVE` whose tag is `NULL` waits for any requestor and sets
the tag to the one it received from; a `RECEIVE` of a server's tag waits for that server's reply. The message is `FROM` / `GIVING` item's storage, so both run units
describe it alike, and the length of the message received lands in the last operand. `CONTINUE AFTER MESSAGE RECEIVED` and `CONTINUE AFTER n SECONDS` stop a
`RECEIVE` from waiting: it is then successful, the item is spaces and the length is zero. A server that ends without replying is answered for with
`EC-MCS-NORMAL-TERMINATION`; one that is killed, with `EC-MCS-ABNORMAL-TERMINATION`. `SEND ... RAISING EXCEPTION name` sends a condition to the requestor, whose
`RECEIVE` is then unsuccessful with it. A `RECEIVE` of `NULL` in a run unit that serves no name is `EC-MCS-NO-REQUESTER` at once.

Whether a statement is successful never depends on checking: `ON EXCEPTION` and `NOT ON EXCEPTION` follow the outcome. The exception condition is set only when
checking for it is enabled (`>>TURN EC-MCS CHECKING ON`); `EC-MCS-IMP`, a failure of the message control system itself, is fatal. Section 3 of
the conformance statement records the determinations (D-MCS-SERVER, D-MCS-LENGTH, D-MCS-WAIT, D-MCS-RAISE, D-MCS-CHECK,
D-MCS-TRANSPORT). Wise Owl COBOL supports the facility on Linux and Windows; macOS runs the same Unix code, untested. A group item that holds message tags can be the message area: the tags travel
with the message in storage order, and a receiving group that holds more tags than the message carried gets NULL for the rest. So does a variable-length group (an OCCURS
DYNAMIC table) that holds a tag.
