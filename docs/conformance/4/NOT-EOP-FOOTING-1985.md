---
order: 28
---
> ⚖ **DETERMINATION — 1985: a WRITE carrying only NOT END-OF-PAGE that prints into the footing area does not transfer**. At
> `--std 85` the end-of-page condition of §1985:VII.3.7.4 GR1 is a state of the page that the LINAGE clause defines, so it
> occurs when a WRITE prints or spaces within the footing area whichever of the END-OF-PAGE and NOT END-OF-PAGE phrases the
> WRITE carries, and §1985:VII.4.7.4 GR9 ("If, during the successful execution of a WRITE statement with the NOT END-OF-PAGE
> phrase, the end-of-page condition does not occur, control is transferred to imperative-statement-2 after execution of the
> input-output operation.") then transfers only on a WRITE that leaves the footing area untouched and does not overflow the
> page. GR18 words the condition for "a given WRITE statement with the END-OF-PAGE phrase"; read literally, a WRITE with only
> NOT END-OF-PAGE would have no such condition, would transfer inside the footing area and would not transfer on page
> overflow, which the paragraph after GR18 defines "with or without an END-OF-PAGE phrase". Two causes of one condition would
> take opposite arms of one phrase, so the 1985 text is read as above. The same code takes the same arm at every edition.
> (kb/Work PB6968.)
