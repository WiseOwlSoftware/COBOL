#!/usr/bin/env python3
"""The 1985 text-layer diff (kb/Work PB6135) on planted pages, one case per finding of its round-1 review.

The tolerance is asymmetric: a PDF word is OCR-NOISE only as the damaged reading of a well-formed Markdown word. A Markdown
word that is malformed or unknown (`file-name-l`, `identifier-i`, `comer`, `date-name-1`), a PDF word the document also uses,
two real words (`of`/`or`, `B-1`/`B-2`), a dropped `not` and a recorded note about something else are never explained;
punctuation and case are classes of their own; the committed result is bound to its inputs."""
import contextlib
import io
import sys

import selftest_cases
from standard_streams import ensure_utf8

D = selftest_cases.subject(__file__)   # scripts/spec/text_layer_diff.py

#: what the planted Markdown spells at least twice (the lexicon of well-formed words)
CORPUS = ("the file is open or of for not name file-name-1 file-name-1 data-name-1 data-name-1 identifier-1 identifier-1 "
          "corner corner B-1 B-1 B-2 B-2 evaluated evaluated consecutive consecutive IS IS the file is open or of for not "
          "name Section Section O O").split()


#: a planted page: its heading, a blank line, then the Markdown from line 3 (`_rows`); `_amendments` writes its notes after a
#: one-line block on that line, so a note governs a one-line planted Markdown
PAGE, FIRST_LINE = "## Page 5\n\n", 3


def _rows(pdf: str, md: str, entries=(), figure: bool = False, amendments=None):
    words = [(w, figure, n) for w, _, n in D.markdown_pages(PAGE + md + "\n")[5]]
    return D.classify_page(pdf.split(), words, list(entries), D.Lexicon.of(CORPUS), amendments=amendments)


def _classes(pdf: str, md: str, entries=(), figure: bool = False, amendments=None):
    return sorted(r["class"] for r in _rows(pdf, md, entries, figure, amendments))


def case_01_ocr_garbling_on_the_pdf_side_is_noise(expect):
    expect.equal("the alignment key folds nothing", D.lite("file-name-l") == D.lite("file-name-1"), False)
    expect.equal("1 read as l in a well-formed identifier", _classes("the file-name-l is open", "the file-name-1 is open"), ["OCR-NOISE"])
    expect.equal("IS read as lS", _classes("the file lS open", "the file IS open"), ["OCR-NOISE"])
    expect.equal("rn read as m", _classes("the comer is open", "the corner is open"), ["OCR-NOISE"])
    expect.equal("a letter lost", _classes("the valuated is open", "the evaluated is open"), ["OCR-NOISE"])
    expect.equal("a letter read as a glyph", _classes("the :onsecutive is open", "the consecutive is open"), ["OCR-NOISE"])
    expect.equal("a stray mark", _classes("the file q~7 is open", "the file is open"), ["OCR-NOISE"])
    expect.equal("the layer's spacing", _classes("the file - name is open", "the file-name is open"), ["OCR-NOISE"])


def case_02_a_malformed_markdown_word_is_unexplained(expect):
    expect.equal("file-name-l is the transcription's", _classes("the file-name-1 is open", "the file-name-l is open"), ["UNEXPLAINED"])
    expect.equal("identifier-i", _classes("the identifier-1 is open", "the identifier-i is open"), ["UNEXPLAINED"])
    expect.equal("comer for corner", _classes("the corner is open", "the comer is open"), ["UNEXPLAINED"])
    expect.equal("date-name-1 for data-name-1", _classes("the data-name-1 is open", "the date-name-1 is open"), ["UNEXPLAINED"])


def case_03_two_real_words_are_never_noise(expect):
    expect.equal("B-1 against B-2", _classes("add a to B-1", "add a to B-2"), ["UNEXPLAINED"])
    expect.equal("of against or", _classes("the file is open of the name", "the file is open or the name"), ["UNEXPLAINED"])
    expect.equal("a digit-suffixed word reaches UNEXPLAINED", _classes("the data-name-1 is open", "the data-name-2 is open"), ["UNEXPLAINED"])
    expect.equal("a word the document also uses", _classes("the file for open", "the file or open"), ["UNEXPLAINED"])


def case_04_a_note_accounts_only_for_its_own_hunk(expect):
    other = ([D._keys("is of mine")], [D._keys("and or yours")])
    expect.equal("a note containing of and or, about something else", _classes("the file is open of the name", "the file is open or the name", [other]), ["UNEXPLAINED"])
    own = ([D._keys("open of the name")], [D._keys("open or the name")])
    expect.equal("the pair the entry records", _classes("the file is open of the name", "the file is open or the name", [own]), ["CORRECTION"])
    expect.equal("a hunk the entry's was does not hold", _classes("the file is open for the name", "the file is open or the name", [own]), ["UNEXPLAINED"])
    note = D.note_entries("## Page 1\n> ⚠ CORRECTED: printed `the file is open of the name`, now `the file is open or the name`\n")[1]
    expect.equal("a note quoting both sides", _classes("the file is open of the name", "the file is open or the name", note), ["CORRECTION"])


def case_05_a_dropped_word_and_a_word_elsewhere_do_not_cancel(expect):
    expect.equal("a dropped not", _classes("the file is not open", "the file is open"), ["UNEXPLAINED"])
    gone_and_gained = _classes("the not file is open for the name or of", "the file is open for the not name or of")
    expect.equal("not gone here and gained there", gone_and_gained, ["UNEXPLAINED", "UNEXPLAINED"])
    expect.equal("an adjacent swap", _classes("the name file is open", "the file name is open"), ["UNEXPLAINED", "UNEXPLAINED"])


def case_06_a_run_in_another_order_is_a_move(expect):
    expect.equal("two words read in another place", _classes("the file name is open or of for", "or of for the file name is open") == ["OCR-NOISE"], True)


def case_07_punctuation_and_case_stay_visible(expect):
    expect.equal("a period for a comma", _classes("the file is open, of the name", "the file is open. of the name"), ["PUNCT"])
    expect.equal("a dropped bracket", _classes("the file [is] open", "the file is open"), ["PUNCT"])
    expect.equal("a capital", _classes("the File is open", "the file is open"), ["CASE"])
    expect.equal("identical text has no row", _classes("the file is open", "the file is open"), [])


def case_08_a_figure_is_reported_apart_and_the_stamp_and_hyphen_go(expect):
    expect.equal("inside a figure", _classes("the file is open", "the name is open", figure=True), ["FIGURE"])
    stamp = "the file Copyright by INCITS. Licensed to X. Downloaded 1. Copying and networking prohibited. is open"
    expect.equal("the stamp is dropped", D.drop_licence_stamp(stamp.split()), "the file is open".split())
    expect.equal("a line-end hyphen joins, the hyphen held", D.join_line_end_hyphens("copy- ing".split(), {D.lite("copying")}),
                 ["copy" + D.JOIN + "ing"])
    expect.equal("a soft hyphen is no difference", _classes("the file is copy- ing open", "the file is copying open"), [])


def case_09_the_result_is_bound_to_its_inputs(expect):
    for edition, run in D.RUNS.items():
        expect.equal(f"{edition}: current inputs are not stale", D.stale(run, {"inputs": D.inputs(run)}), [])
        named = ["ledger", "markdown", "script"] + (["reader"] if run.converted else []) + \
                (["verdicts"] if run.verdicts.is_file() else [])
        expect.equal(f"{edition}: a result with no digests is stale on every input", sorted(D.stale(run, {"inputs": {}})),
                     sorted(named))
        changed = dict(D.inputs(run), markdown_sha256="0" * 64)
        expect.equal(f"{edition}: a changed Markdown is named", D.stale(run, {"inputs": changed}), ["markdown"])
    other = D.inputs(D.RUNS[2002])
    expect.equal("1985's result is stale against 2002's inputs", sorted(D.stale(D.RUNS[1985], {"inputs": other})),
                 ["ledger", "markdown", "verdicts"])
    expect.equal("2002 is read by text_layer.py's rules: a change there is a stale input", "reader_sha256" in other, True)


def _arbitrated(pdf: str, md: str, tess: str):
    rows = _rows(pdf, md)
    D.arbitrate_rows(rows, tess)
    return sorted(r["class"] for r in rows)


def case_10_a_second_reading_arbitrates_by_place(expect):
    pdf, md = "the file is open of the name", "the file is open or the name"
    expect.equal("tesseract reads the Markdown's word", _arbitrated(pdf, md, "the file is open or the name"), ["OCR-ARBITRATED"])
    expect.equal("tesseract reads the layer's word", _arbitrated(pdf, md, "the file is open of the name"), ["LIKELY-ERROR"])
    expect.equal("neither reading", _arbitrated(pdf, md, "the file is open for the name"), ["UNEXPLAINED"])
    expect.equal("both readings (two places)", _arbitrated(pdf, md, "the file is open or the name the file is open of the name"), ["UNEXPLAINED"])
    expect.equal("the words elsewhere on the page are no support", _arbitrated(pdf, md, "or file is open for of name"), ["UNEXPLAINED"])
    expect.equal("a dropped not, tesseract has none", _arbitrated("the file is not open", "the file is open", "the file is open"), ["OCR-ARBITRATED"])
    expect.equal("a dropped not, tesseract has it", _arbitrated("the file is not open", "the file is open", "the file is not open"), ["LIKELY-ERROR"])
    rows = _rows(pdf, md)
    D.arbitrate_rows(rows, "the file is open or the name")
    expect.equal("the evidence is kept", "open or the" in rows[0]["tesseract"], True)
    expect.equal("no private field is left", "_src" in rows[0], False)
    stamped = _rows(pdf, md)
    D.arbitrate_rows(stamped, "Licensed to X Downloaded 1 the file is open or the name Single user license")
    expect.equal("the purchaser's stamp is never kept as evidence", "icens" in stamped[0].get("tesseract", ""), False)


NOTE_AMENDMENT = ("> ⚠ **CORRECTED — see the Errata (C40).** The standard prints `The standard defines 11 modules` (page 21). "
                  "Amendment 1, its change for page I-1, applied in place: \"Replace\". Corrected to `defines 12 modules`.")
NOTE_DAMAGE = ("> ⚠ **CORRECTED — see the Errata (C2).** The standard prints `Presentation Rules _ables` (page 17): a damaged "
               "letter on the printed page, which the transcription had reproduced. Corrected to `Tables`.")


def _amendments(*notes: str, page: str | None = None):
    """The page's amendment notes, each written after the one-line block on FIRST_LINE (or in the planted `page` text)."""
    return D.amendment_notes(page if page is not None else PAGE + "governed\n\n" + "\n\n".join(notes) + "\n").get(5)


def case_11_an_amendment_note_governs_the_words_it_quotes(expect):
    am = _amendments(NOTE_AMENDMENT)
    expect.equal("a note that says an Amendment was applied in place is read", am is not None and len(am), 1)
    expect.equal("a damaged-letter note is no amendment", _amendments(NOTE_DAMAGE), None)
    pdf, md = "the standard defines 11 modules of cobol", "the standard defines 12 modules of cobol"
    expect.equal("the layer's words are the note's printed words", _classes(pdf, md, amendments=am), ["AMENDMENT-APPLIED"])
    expect.equal("with no amendment note it is unexplained", _classes(pdf, md), ["UNEXPLAINED"])
    other = "the file lists 11 files of cobol"
    expect.equal("words the note does not quote are not governed", _classes(other, "the file lists 12 files of cobol", amendments=am), ["UNEXPLAINED"])
    expect.equal("a run with no neighbour in the quote is not governed", _classes("an open 11 or", "an open 12 or", amendments=am), ["UNEXPLAINED"])
    expect.equal("the Markdown's number is not the amended one", _classes(pdf, "the standard defines 13 modules of cobol", amendments=am), ["UNEXPLAINED"])
    expect.equal("a damaged amended word is not the amended text", _classes(pdf, "the standard defines 12 moduls of cobol", amendments=am), ["UNEXPLAINED"])
    expect.equal("words the Markdown dropped, the note does not drop", _classes(pdf, "the standard defines of cobol", amendments=am), ["UNEXPLAINED"])
    drop = _amendments("> ⚠ **CORRECTED — see the Errata (C9).** The standard prints `one two three a big file is open now here` (page 5). "
                       "Amendment 1, applied in place. Corrected to `one two three a file is open now here`.")
    p_drop = "one two three a big file is open now here"
    expect.equal("words the amended text drops, the Markdown drops", _classes(p_drop, "one two three a file is open now here", amendments=drop), ["AMENDMENT-APPLIED"])
    expect.equal("words the amended text keeps, the Markdown drops", "AMENDMENT-APPLIED" in _classes(p_drop, "one two three a big is open now here", amendments=drop), False)
    added = _amendments("> ⚠ **CORRECTED — see the Errata (C8).** The standard prints `one two three a file is open now here` (page 5). "
                        "Amendment 1, applied in place. Corrected to `one two three a big file is open now here`.")
    p_add = "one two three a file is open now here"
    expect.equal("words the amended text adds, the Markdown adds", _classes(p_add, "one two three a big file is open now here", amendments=added), ["AMENDMENT-APPLIED"])
    expect.equal("words the amended text does not add", "AMENDMENT-APPLIED" in _classes(p_add, "one two three a huge file is open now here", amendments=added), False)


def case_12_zero_read_as_o_in_a_number(expect):
    z = D.zero_read_as_o
    expect.equal("a number of two digits", z(["1oo"], ["100"]), True)
    expect.equal("a lone 0 is never decided by context", z(["o"], ["0"]), False)
    expect.equal("other letters differ too", z(["1ob"], ["100"]), False)
    expect.equal("the reverse (the Markdown has the letter) is no noise", z(["0"], ["o"]), False)
    expect.equal("both readers give 1OO: noise", _arbitrated("the 1OO file", "the 100 file", "the 1OO file"), ["OCR-NOISE"])
    expect.equal("tesseract has the number: the layer's reading is the damage", _arbitrated("the 1OO file", "the 100 file", "the 100 file"), ["OCR-ARBITRATED"])
    expect.equal("a quoted list O between letters and digits stays likely", _arbitrated("the Z O 9 file", "the Z 0 9 file", "the Z O 9 file"), ["LIKELY-ERROR"])
    expect.equal("a lone O beside a digit stays likely", _arbitrated("the 1 O file", "the 1 0 file", "the 1 O file"), ["LIKELY-ERROR"])


def case_13_the_excerpt_is_the_aligned_block(expect):
    rows = _rows("open comer of name", "open corner or name")
    un = [r for r in rows if r["class"] == "UNEXPLAINED"]
    expect.equal("one unexplained row", len(un), 1)
    expect.equal("its Markdown excerpt keeps the words that paired off", un[0]["md"], "corner or")
    expect.equal("its text-layer excerpt too", un[0]["pdf"], "comer of")


AMEND_MD = ("## Page 831\n\n| Page No. | Change |\n|---|---|\n"
            "| I-1 | Replace the sentence the file is open when read it then closed. |\n"
            "| I-7 | Replace the sentence the record is closed after the write |\n"
            "| I-9 | Replace the sentence the key is not valid |\n")
#: the planted change lists: the one page 831
LISTS = (range(831, 832),)


def _entries(md: str = AMEND_MD, lists=LISTS):
    return D.amendment_entries(md, lists)


def _note(printed: str, page: str = "I-1", instr: str = "Replace the sentence the file is open when read it then closed.",
          at: int = 831) -> str:
    quote = f': "{instr}"' if instr else ""
    return (f"> ⚠ **CORRECTED — see the Errata (C7).** The standard prints `{printed}` (page 5, folio {page}). Amendment 1, its "
            f"change for page {page} (page {at}, folio A-1), applied in place{quote}. Corrected to the text above.")


def _entry_classes(pdf: str, md: str, **note):
    notes = _amendments(_note("the file is shut when read it", **note))
    am, missing = D.with_cited_text({5: notes}, _entries())
    return _classes(pdf, md, amendments=am[5]), missing


def case_14_the_amended_text_is_the_notes_own_entry_of_the_amendment_page(expect):
    notes = _amendments(_note("the file is shut when read it"))
    expect.equal("the Amendment page and page cell are read from the note", (notes[0][2][0], notes[0][2][1]), (831, D.fold("I-1")))
    expect.equal("a note that quotes no amended text has none of its own", notes[0][1], [])
    expect.equal("the control: the entry holds the amended word",
                 _entry_classes("a b the file is shut when read it x", "a b the file is open when read it x"), (["AMENDMENT-APPLIED"], 0))
    cls, _ = _entry_classes("a b the file is shut when read it x", "a b the file is closed when read it x")
    expect.equal("a word of ANOTHER change on the same page is no evidence (round-3 probe)", "AMENDMENT-APPLIED" in cls, False)
    cls, _ = _entry_classes("a b the file is shut when read it x", "a b the file is not valid when read it x")
    expect.equal("words of another change on the page", "AMENDMENT-APPLIED" in cls, False)
    cls, _ = _entry_classes("a b the file is shut when read it x", "a b the file is read x")
    expect.equal("dropped words the entry does not drop", "AMENDMENT-APPLIED" in cls, False)
    cls, n = _entry_classes("a b the file is shut when read it x", "a b the file is open when read it x", instr="Replace the unknown sentence of nothing here")
    expect.equal("an instruction no change opens: not located, not applied", ("AMENDMENT-APPLIED" in cls, n), (False, 1))
    cls, n = _entry_classes("a b the file is shut when read it x", "a b the file is open when read it x", instr="")
    expect.equal("a note with no instruction: not located", ("AMENDMENT-APPLIED" in cls, n), (False, 1))
    cls, n = _entry_classes("a b the file is shut when read it x", "a b the file is open when read it x", page="I-2")
    expect.equal("a page cell no change has: not located", ("AMENDMENT-APPLIED" in cls, n), (False, 1))
    twin = AMEND_MD + "| I-1 | Replace the sentence the file is open when read it then closed. |\n"
    expect.equal("two changes open alike: ambiguous, not located", D.with_cited_text({5: notes}, _entries(twin))[1], 1)
    other = _amendments(_note("the file is shut when read it", at=832))
    expect.equal("another Amendment page's change is no evidence", D.with_cited_text({5: other}, _entries())[1], 1)
    expect.equal("a page outside the change lists is no change list", D.with_cited_text({5: notes}, _entries(lists=(range(832, 840),)))[1], 1)
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        D.verdict({"edition": 1985, "pages": {}, "amendment_entries_not_located": 3})
    expect.equal("the summary names the count", "amendment entry not located: 3" in out.getvalue(), True)


def case_14b_a_change_is_read_in_every_form_the_transcription_sets_it(expect):
    """kb/Work PB6135 (2026-12-05): the change lists are read from the Markdown's own transcription of their pages, in the
    three forms it sets a change in (a table row, a paragraph with its page cell in bold, a page cell on lines of its own),
    across a page break, and never past the end of its list."""
    md = ("## Page 831\n\n| <u>Page No.</u> | <u>Change to ANSI X3.23-1985</u> |\n|---|---|\n"
          "| III-1<br>thru<br>III-26 | Replace the definitions as follows:<br><br><u>Data Item</u>. A unit of data. |\n\nA-1\n\n"
          "## Page 832\n\n<u>Page No.</u> | <u>Change to ANSI X3.23-1985</u>\n\n<u>Key Word</u>. A reserved word or function-name.\n\n"
          "**IV-21 (T)** Paragraph 4.3.8.2.3, add new syntax rule 7 as follows:\n\n(7) The subscript ALL may be used.\n\n"
          "> ⚠ **CORRECTED — a note of the transcription.** Never a word of a change.\n\n"
          "XVII-93\n(A-24)\n\nInsert items 85 through 87 after item 84.\n\n(85) ALPHABET clause.\n\nA-2\n\n"
          "## Page 833\n\nSECTION A: INTRINSIC FUNCTION MODULE\n")
    entries = D.amendment_entries(md, (range(831, 833),))
    expect.equal("three changes", [(sorted(p), c) for p, c, _ in entries],
                 [([831, 832], D.fold("III-1")), ([832], D.fold("IV-21")), ([832], D.fold("XVII-93"))])
    words = [" ".join(w) for _, _, w in entries]
    expect.equal("a change runs on across the page break, its furniture dropped",
                 words[0], " ".join(D.fold(w) for w in "Replace the definitions as follows: Data Item. A unit of data. Key Word. A reserved word or function-name.".split()))
    expect.equal("a paragraph change: its instruction and the text it gives", words[1].split()[:2], [D.fold("Paragraph"), D.fold("4.3.8.2.3,")])
    expect.equal("a note of the transcription is no word of a change", D.fold("transcription") in words[1].split(), False)
    expect.equal("a page cell on lines of its own is one cell, the instruction below it",
                 words[2].split()[:3], [D.fold("Insert"), D.fold("items"), D.fold("85")])
    expect.equal("no change runs on past its list", D.fold("SECTION") in words[2].split(), False)
    note = D.amendment_notes(PAGE + "governed\n\n" + _note("x", page="III-1 thru III-26", instr="Replace the definitions as follows", at=832) + "\n")[5]
    expect.equal("a note names the change its page continues", D.with_cited_text({5: note}, entries)[1], 0)
    long = ("## Page 831\n\n| Page No. | Change |\n|---|---|\n"
            "| VI-16 | Paragraph 4.5.4 of SPECIAL-NAMES paragraph, general rule 4d, subitem 4, replace the first sentence |\n"
            "| VI-16 | Paragraph 4.5.4 of SPECIAL-NAMES paragraph, general rule 4d, renumber subitems 4 and 5 |\n")
    for instr, want in (("Paragraph 4.5.4 of SPECIAL-NAMES paragraph, general rule 4d, renumber subitems 4 and 5", "renumber"),
                        ("Paragraph 4.5.4 of SPECIAL-NAMES paragraph, general rule 4d, subitem 4, replace the first sentence: 'If'", "subitem")):
        n = D.amendment_notes(PAGE + "governed\n\n" + _note("x", page="VI-16", instr=instr) + "\n")[5]
        am, missing = D.with_cited_text({5: n}, D.amendment_entries(long, LISTS))
        expect.equal(f"two changes that open alike: the one the note opens furthest ({want})",
                     (missing, D.fold(want) in am[5][0][1][0]), (0, True))
    short = D.amendment_notes(PAGE + "governed\n\n" + _note("x", page="VI-16", instr="Paragraph 4.5.4 of SPECIAL-NAMES") + "\n")[5]
    expect.equal("a quote shorter than MATCHED words that opens both: not located",
                 D.with_cited_text({5: short}, D.amendment_entries(long, LISTS))[1], 1)
    stray = D.amendment_notes(PAGE + "governed\n\n" + _note("x", page="VI-16", instr="general rule 4d, renumber subitems 4 and 5 to new subitems") + "\n")[5]
    expect.equal("a quote from the middle of an instruction opens no change", D.with_cited_text({5: stray}, D.amendment_entries(long, LISTS))[1], 1)


def case_15_an_insertion_is_anchored_at_its_place_in_the_entry(expect):
    """kb/Work PB6144: a Markdown-only run has no printed side to locate it, so its neighbours must stand around it in the
    note's entry; and the entry holds no word of the next change's page cell (the round-4 review probes)."""
    notes = _amendments(_note("the file is shut when read it"))
    am, _ = D.with_cited_text({5: notes}, _entries())

    def applied(pdf: str, md: str, run: str | None = None, amendments=am[5]) -> bool:
        """The row of the inserted `run` (every row when None) is AMENDMENT-APPLIED."""
        return "AMENDMENT-APPLIED" in [r["class"] for r in _rows(pdf, md, amendments=amendments) if run is None or r["md"] == run]

    expect.equal("a correct one-word insertion still passes", _entry_classes("a b the file is when read it x", "a b the file is open when read it x"),
                 (["AMENDMENT-APPLIED"], 0))
    expect.equal("a correct run of four words still passes", _entry_classes("a the sentence the read it then x", "a the sentence the file is open when read it then x"),
                 (["AMENDMENT-APPLIED"], 0))
    expect.equal("a run of the entry inserted at another place (probe: a misplaced duplicate)",
                 applied("a b c d e f g h the file is shut when read it x", "a b c the file is d e f g h the file is open when read it x", "the file is"), False)
    expect.equal("a run of the entry inserted again after itself", applied("a b the file is shut when read it x", "a b the file is open when read it the file is x", "the file is"), False)
    expect.equal("an insertion whose one neighbour only matches", applied("a b the file is when read it x", "a b the file is open x read x"), False)
    expect.equal("an insertion at the page's edge has no anchor", applied("open when read it x", "the file is open when read it x"), False)
    expect.equal("a stray next-change page cell", applied("a b the file is shut when read it x", "a b the file is open when read it 17 x", "17"), False)
    entry = D.entry_text(_entries(), notes[0][2])
    expect.equal("the entry ends at its own last word, before the next change's page cell", entry[-2:], [D.fold("then"), D.fold("closed.")])


KEY_MD = ("## Page 831\n\n| Page No. | Change |\n|---|---|\n"
          "| I-1 | Replace the sentence the key is not a name at all. |\n| I-7 | Replace the sentence the record is closed |\n")


def case_16_a_note_excuses_only_the_block_it_governs(expect):
    """kb/Work PB6144 round 1: a note governs the Markdown block it is attached to (the nearest block above it), and a
    difference outside that block is never AMENDMENT-APPLIED, whatever words the entry holds."""
    note = _note("the key is a name at all", instr="Replace the sentence the key is not a name at all.")

    def classes(pdf: str, md: str, page_md: str | None = None, run: str | None = None) -> list[str]:
        """The classes of the rows of `run` (every row when None); the note sits after the first block of `md`."""
        blocks = md.split("\n\n")
        text = PAGE + "\n\n".join([blocks[0], note, *blocks[1:]]) + "\n"
        am, missing = D.with_cited_text({5: _amendments(page=page_md if page_md is not None else text)}, _entries(KEY_MD))
        words = [(w, False, n) for w, _, n in D.markdown_pages(text)[5]]
        rows = D.classify_page(pdf.split(), words, [], D.Lexicon.of(CORPUS), amendments=am[5])
        return [r["class"] for r in rows if run is None or r["md"] == run]

    printed = "a b the key is a name at all x c d this item is a name y"
    expect.equal("the control: the amended sentence in the governed block",
                 classes(printed, "a b the key is not a name at all x\n\nc d this item is a name y"), ["AMENDMENT-APPLIED"])
    expect.equal("the reviewer's probe: `not` gained by the look-alike in another block",
                 "AMENDMENT-APPLIED" in classes(printed, "a b the key is a name at all x\n\nc d this item is not a name y", run="not"), False)
    expect.equal("the look-alike changed as well as the amended sentence: only the governed one is applied",
                 classes(printed, "a b the key is not a name at all x\n\nc d this item is not a name y"), ["AMENDMENT-APPLIED", "UNCOVERED"])
    expect.equal("the amended sentence in a block the note does not follow",
                 "AMENDMENT-APPLIED" in classes("c d this item is a name y a b the key is a name at all x",
                                                "c d this item is a name y\n\na b the key is not a name at all x"), False)
    expect.equal("a note at the top of its page governs nothing",
                 _amendments(page=PAGE + note + "\n\na b the key is not a name at all x\n")[0][3], None)
    expect.equal("a note past another note governs the block above both",
                 _amendments(page=PAGE + "one\ntwo\n\n" + _note("other") + "\n\n" + note + "\n")[1][3], (3, 4))
    expect.equal("a figure is one block, blank lines and all",
                 _amendments(page=PAGE + "<pre>\nA\n\nB\n</pre>\n\n" + note + "\n")[0][3], (3, 7))
    expect.equal("a fenced figure is one block too",
                 _amendments(page=PAGE + "```\nA\n\nB\n```\n" + note + "\n")[0][3], (3, 7))


def case_17_an_insertion_is_anchored_on_the_entrys_own_run_inside_a_wide_block(expect):
    """kb/Work PB6204: inside one governed block a neighbour word a side is no place; the insertion needs ANCHOR (three)
    words of the entry's own run on each side. The probe is one wide paragraph where `is` and `a` stand around `not` in
    the amended sentence and again in a sentence the Amendment does not touch."""
    note = _note("the key is a name at all", instr="Replace the sentence the key is not a name at all.")
    printed = "a b the key is a name at all x c d this item is a name y"

    def applied(md: str, run: str = "not") -> bool:
        page = PAGE + md + "\n\n" + note + "\n"
        am, _ = D.with_cited_text({5: _amendments(page=page)}, _entries(KEY_MD))
        words = [(w, False, n) for w, _, n in D.markdown_pages(page)[5]]
        rows = D.classify_page(printed.split(), words, [], D.Lexicon.of(CORPUS), amendments=am[5])
        return "AMENDMENT-APPLIED" in [r["class"] for r in rows if r["md"] == run]

    expect.equal("the control: the amended sentence's own insertion", applied("a b the key is not a name at all x c d this item is a name y"), True)
    expect.equal("the probe: `not` in a sentence the Amendment does not touch, in the same block",
                 applied("a b the key is a name at all x c d this item is not a name y"), False)
    expect.equal("the entry's words on the left only", applied("a b the key is not a thing at all x c d this item is a name y"), False)
    expect.equal("the entry's words on the right only", applied("a b my key is not a name at all x c d this item is a name y"), False)
    expect.equal("fewer than three words of the page on a side", applied("key is not a name at all x c d this item is a name y"), False)
    expect.equal("the anchor is three words", D.ANCHOR, 3)


def _printed(*lines: str) -> list:
    """A planted text layer: each argument one printed line, top to bottom (12 points apart), of `word@x` items (the word's
    left edge; a bare word stands right of the one before it), in the layer's stream order line by line. A word written
    `word@-` has no box (a word the reading joined)."""
    out: list = []
    for y, text in enumerate(lines):
        x = 0.0
        for item in text.split():
            word, _, at = item.partition("@")
            if at == "-":
                out.append(word)
                continue
            x = float(at) if at else x + 60.0
            out.append(D.Word(word, (x, 12.0 * y, x + 6.0 * len(word), 12.0 * y + 10.0)))
    return out


def _groups(md: str) -> list[tuple[int, int]]:
    return [(g.lo, g.hi) for g in D.table_header_groups(PAGE + md + "\n").get(5, [])]


def _table_classes(pdf, md: str):
    """The classes of a planted page whose table headers are read from its Markdown (`table_header_groups`). `pdf` is a
    planted layer (`_printed`) or a string of words with no box."""
    page = PAGE + md + "\n"
    words = [(w, False, n) for w, _, n in D.markdown_pages(page)[5]]
    lex = D.Lexicon.of(CORPUS + "ELEMENT STD 2ND 3RD ELEMENT STD 2ND 3RD".split())  # the document spells its header words many times
    layer = pdf.split() if isinstance(pdf, str) else pdf
    return sorted(r["class"] for r in D.classify_page(layer, words, [], lex, headers=D.table_header_groups(page).get(5)))


def case_18_a_table_header_the_layer_reads_in_another_order_is_one_reading(expect):
    """kb/Work PB6135, PB6209: a header cell that wraps is read line by line across the columns by the layer. The leftover
    words beside the header row must be the same words, as a bag, as the header row's leftover words in the Markdown (a
    necessary condition), and the header's whole reading must hold the printed layout of the Markdown's cells: each cell's
    words in its order, and the cells where the grid puts them (a swap of two cells is a bag the rule once excused)."""
    pipe = "| ELEMENT | 2ND STD | 3RD STD |\n|---|---|---|\n| name | file | open |"
    body = "name@10 file@200 open@300"
    wrapped = _printed("2ND@200 3RD@300", "ELEMENT@10 STD@200 STD@300", body)
    expect.equal("the header groups are the header row's line", _groups(pipe), [(3, 3)])
    expect.equal("a header cell wrapped to rows: the layer's order is one reading", _table_classes(wrapped, pipe), ["TABLE-HEADER"])
    expect.equal("the same words, in the Markdown's own order, are no difference",
                 _table_classes(_printed("ELEMENT@10 2ND@200 STD 3RD@300 STD", body), pipe), [])
    expect.equal("a header word the layer reads as another word is not a reading",
                 "TABLE-HEADER" in _table_classes(_printed("2ND@200 3RD@300", "ELEMENT@10 STD@200 FOR@300", body), pipe), False)
    expect.equal("a header word the layer lacks is not a reading",
                 "TABLE-HEADER" in _table_classes(_printed("2ND@200", "ELEMENT@10 STD@200 STD@300", body), pipe), False)
    expect.equal("a header word the layer has twice is not a reading",
                 "TABLE-HEADER" in _table_classes(_printed("2ND@200 3RD@300", "ELEMENT@10 STD@200 STD@300 STD@400", body), pipe), False)
    # PB6209 item 1: the same bag in another layout is no reading of the Markdown's header
    expect.equal("two header cells swapped across the columns (the print's 3RD STD stands left of its 2ND STD)",
                 "TABLE-HEADER" in _table_classes(_printed("3RD@200 2ND@300", "ELEMENT@10 STD@200 STD@300", body), pipe), False)
    expect.equal("two single-word cells swapped on one line",
                 "TABLE-HEADER" in _table_classes(_printed("STD@10 ELEMENT@200", "name@10 file@200"),
                                                  "| ELEMENT | STD |\n|---|---|\n| name | file |"), False)
    expect.equal("a cell whose words the print stacks in another order",
                 "TABLE-HEADER" in _table_classes(_printed("STD@200 3RD@300", "ELEMENT@10 2ND@200 STD@300", body), pipe), False)
    expect.equal("a header word with no printed box fails closed",
                 "TABLE-HEADER" in _table_classes(_printed("2ND@- 3RD@300", "ELEMENT@10 STD@200 STD@300", body), pipe), False)
    expect.equal("a body row is no header: the same words are unexplained",
                 "TABLE-HEADER" in _table_classes(_printed("name@10 file@200 open@300", "note@10 2ND@200 STD"),
                                                  "| name | file | open |\n|---|---|---|\n| 2ND STD | note |"), False)
    expect.equal("no table, no header", "TABLE-HEADER" in _table_classes(wrapped[:5], "ELEMENT 2ND STD 3RD STD"), False)
    expect.equal("a stray header word far from the header is no part of it",
                 "TABLE-HEADER" in _table_classes(_printed("2ND@200", "ELEMENT@10 STD@200", body, "x " * 8, "3RD@300 STD@300"),
                                                  pipe + "\n" + " ".join("x" for _ in range(8))), False)
    html = "<table>\n<tr>\n<th>ELEMENT</th>\n<th>2ND<br>STD</th>\n</tr>\n<tr>\n<th>3RD STD</th>\n</tr>\n<tr><td>name</td><td>file</td></tr>\n</table>"
    expect.equal("`<th>` rows with only tags between them are one header group", _groups(html), [(5, 9)])
    expect.equal("a wrapped HTML header read in another order",
                 _table_classes(_printed("2ND@200", "ELEMENT@10 STD@200", "3RD@10 STD", "name@10 file@200"), html), ["TABLE-HEADER"])
    expect.equal("a body row between header rows ends the group",
                 _groups("<tr><th>a</th></tr>\n<tr><td>b</td></tr>\n<tr><th>c</th></tr>"), [(3, 3), (5, 5)])
    # PB6209 item 2: a `<td>` row is a body row; the transcription marks a printed header `<th>` (pp. 612, 617)
    expect.equal("a table whose top row is `<td>` has no header", _groups("<table>\n<tr><td>a</td><td>b</td></tr>\n</table>"), [])
    # the grid: a rowspan and a colspan take their places, and a spanning cell stands above the cells it spans
    span = ("<table>\n<tr><th rowspan=\"2\">FIRST</th><th colspan=\"2\">SECOND SYMBOL</th></tr>\n"
            "<tr><th>left</th><th>right</th></tr>\n<tr><td>name</td><td>file</td><td>open</td></tr>\n</table>")
    cells = D.table_header_groups(PAGE + span + "\n")[5][0].cells
    expect.equal("the cells of a header with a rowspan and a colspan, placed in the grid",
                 [(c.rows, c.cols, c.keys) for c in cells],
                 [((0, 2), (0, 1), ("first",)), ((0, 1), (1, 3), ("second", "symbol")), ((1, 2), (1, 2), ("left",)),
                  ((1, 2), (2, 3), ("right",))])
    printed = _printed("SECOND@200 SYMBOL", "FIRST@10 left@200 right@300", "name@10 file@200 open@300")
    expect.equal("a spanning cell read across its children's line: one reading", _table_classes(printed, span), ["TABLE-HEADER"])
    under = _printed("FIRST@10 left@200 right@300", "SECOND@200 SYMBOL", "name@10 file@200 open@300")
    expect.equal("a spanning cell printed under the cells it spans is no reading",
                 "TABLE-HEADER" in _table_classes(under, span), False)
    expect.equal("lines that mix pipe and HTML cells have no grid", D.header_cells(["| a | b |", "<th>c</th>"]), None)


def case_18b_a_layer_word_keeps_its_printed_box(expect):
    """The header's layout is read from each text-layer word's box: the stamp's removal keeps the other words' boxes, and a
    typeset row's words (2002) take their spans' boxes at their characters' share."""
    stamp = "Copyright by INCITS. Licensed to X. Downloaded 1. Copying and networking prohibited.".split()
    words = [D.Word("the", (1, 2, 3, 4))] + stamp + [D.Word("open", (5, 6, 7, 8))]
    kept = D.drop_licence_stamp(words)
    expect.equal("the stamp goes, the words around it keep their boxes", [(w, D.box_of(w)) for w in kept],
                 [("the", (1, 2, 3, 4)), ("open", (5, 6, 7, 8))])
    expect.equal("a word the stamp cuts keeps its outside part as text",
                 D.drop_licence_stamp(("is " + " ".join(stamp) + "x more").split()), ["is", "x", "more"])
    row = [D.text_layer.Span("Final Value", "Cambria", 10.0, 100.0, 50.0, 155.0, 60.0),
           D.text_layer.Span(",", "Cambria", 10.0, 155.0, 50.0, 157.0, 60.0)]
    placed = D.placed_words(row)
    expect.equal("a typeset row's words with their boxes", [(w, D.box_of(w)) for w in placed],
                 [("Final", (100.0, 50.0, 125.0, 60.0)), ("Value,", (130.0, 50.0, 157.0, 60.0))])
    expect.equal("the row reads as set_apart reads it", " ".join(placed), D.text_layer.set_apart(row, D.PRINTED_GAP))


def _renumbered(md_pages: dict[int, str], pdf_pages: dict[int, str]) -> dict[int, int]:
    """page -> its FOOTNOTE-RENUMBERED rows, for a planted document of several pages: the marker series is proven over the
    whole document (`proven_renumberings`), as `main` proves it, then each page is classified."""
    text = "".join(f"## Page {p}\n\n{md}\n" for p, md in md_pages.items())
    md = D.markdown_pages(text)
    pdf = {p: s.split() for p, s in pdf_pages.items()}
    proven = D.proven_renumberings(md, pdf)
    lex = D.Lexicon.of(CORPUS)
    return {p: [r["class"] for r in D.classify_page(pdf[p], md[p], [], lex, proven=proven)].count("FOOTNOTE-RENUMBERED")
            for p in md}


#: An Amendment inserted rule (1) on page 5 and the transcription numbers every later rule one higher; page 6 continues.
MD5 = "alpha beta\n(1) gamma delta epsilon zeta\n(2) the file is open now\n(3) the name is open here"
PRINT5 = "alpha beta (1) the file is open now (2) the name is open here"
MD6 = "omega\n(4) corner of the file\n(5) data-name-1 is evaluated twice"
PRINT6 = "omega (3) corner of the file (4) data-name-1 is evaluated twice"


def case_19_a_marker_renumbered_is_proven_by_its_whole_series(expect):
    """kb/Work PB6135, PB6209: the transcription numbers rules (and footnotes) higher than the print after an Amendment's
    insertion. A marker hunk is FOOTNOTE-RENUMBERED only when its series proves it, across pages: the Markdown's markers
    consecutive from the series' 1, the print numbering the same text, and the offset rising only across a marker the
    print does not number. The in-page evidence alone (one offset, seen twice on the page) once excused a renumbering that
    is wrong on the page after the insertion."""
    expect.equal("the series across two pages: each renumbered marker one reading",
                 _renumbered({5: MD5, 6: MD6}, {5: PRINT5, 6: PRINT6}), {5: 1, 6: 2})
    expect.equal("the markers as printed are no difference",
                 _renumbered({5: MD5.replace("(1) gamma delta epsilon zeta\n", "").replace("(2)", "(1)").replace("(3)", "(2)")},
                             {5: PRINT5}), {5: 0})
    expect.equal("a wrong renumbering on the page after the insertion (one offset, twice on its page) is none of it",
                 _renumbered({5: MD5, 6: MD6.replace("(5)", "(6)").replace("(4)", "(5)")}, {5: PRINT5, 6: PRINT6}), {5: 1, 6: 0})
    expect.equal("a lone renumbered marker on the next page is proven by its series",
                 _renumbered({5: MD5, 6: "omega\n(4) corner of the file"}, {5: PRINT5, 6: "omega (3) corner of the file"}),
                 {5: 1, 6: 1})
    expect.equal("a series that does not start at its 1 proves nothing",
                 _renumbered({5: MD5.replace("(1) gamma delta epsilon zeta\n", ""), 6: MD6},
                             {5: PRINT5.replace("(1)", "(0)").replace("(2)", "(1)"), 6: PRINT6}), {5: 0, 6: 0})
    expect.equal("an offset that rises with no marker inserted before it is none of it",
                 _renumbered({5: "alpha beta\n(1) the file is open now\n(2) the name is open here"},
                             {5: "alpha beta (1) the file is open now (1) the name is open here"}), {5: 0})
    expect.equal("a marker whose text the print does not number is not proven",
                 _renumbered({5: MD5, 6: MD6}, {5: PRINT5, 6: PRINT6.replace("data-name-1 is", "my name is")})[6], 1)
    expect.equal("a hunk with another word in it is none of it",
                 _renumbered({5: MD5, 6: MD6}, {5: PRINT5, 6: PRINT6.replace("omega (3)", "sigma (3)")})[6], 1)
    expect.equal("a marker numbered lower than the print is no renumbering",
                 _renumbered({5: "alpha beta\n(1) the file is open now\n(1) the name is open here"},
                             {5: "alpha beta (1) the file is open now (2) the name is open here"}), {5: 0})
    expect.equal("rules numbered `n.` are a series of their own, and the layer's damaged word beside one is no other word",
                 _renumbered({5: "alpha\n1. gamma delta epsilon\n2. the file-name-1. is open\n3. corner of the file"},
                             {5: "alpha 1. the file-name-l. is open 2. corner of the file"}), {5: 1})
    expect.equal("a marker inside a line is no rule marker", _renumbered({5: MD5.replace("\n(3)", " (3)")}, {5: PRINT5}), {5: 0})


def case_20_an_uncovered_run_is_weighed_by_the_second_reading_too(expect):
    """kb/Work PB6135: Markdown words the layer lacks (UNCOVERED) take the same positional second reading as an UNEXPLAINED
    row: the second reading holding them at that place confirms the Markdown, its neighbours touching without them is two
    readings against the transcription, and their presence elsewhere on the page only is no witness either way."""
    pdf, md = "the file is the name", "the file is open or the name"
    expect.equal("the layer alone lacks them", _classes(pdf, md), ["UNCOVERED"])
    expect.equal("tesseract reads them at that place", _arbitrated(pdf, md, "the file is open or the name"), ["OCR-ARBITRATED"])
    expect.equal("tesseract, too, reads the print without them", _arbitrated(pdf, md, "the file is the name"), ["LIKELY-ERROR"])
    expect.equal("tesseract reads them elsewhere only", _arbitrated(pdf, md, "the file is the name corner open or"), ["UNCOVERED"])
    expect.equal("tesseract reads neither", _arbitrated(pdf, md, "corner of for"), ["UNCOVERED"])


def case_21_each_edition_is_one_row_of_the_table(expect):
    """The per-edition table: an edition's PDF and Markdown are spec_pdf's, its ledger and committed result are named for
    it, and only 2002's page is read as text_layer.py's converter read it (1985's OCR layer keeps its stream order and its
    running heads, which its Markdown transcribes). No edition is a default: `--edition` is required."""
    expect.equal("the editions measured", sorted(D.RUNS), [1985, 2002])
    for edition, run in D.RUNS.items():
        expect.equal(f"{edition}: the Markdown is spec_pdf's", run.markdown, D.spec_pdf.markdown(edition))
        expect.equal(f"{edition}: the ledger", run.ledger.name, f"LEDGER-{edition}.json")
        expect.equal(f"{edition}: the committed result", run.result.name, f"TEXT-LAYER-DIFF-{edition}.json")
        expect.equal(f"{edition}: the re-run names the edition", f"--edition {edition}" in run.rerun, True)
    expect.equal("1985 reads the stream", D.RUNS[1985].converted, False)
    expect.equal("2002 reads as its converter", D.RUNS[2002].converted, True)
    expect.equal("1985's base index is held elsewhere", (807 in D.RUNS[1985].removed, 819 in D.RUNS[1985].removed,
                                                          820 in D.RUNS[1985].removed), (True, True, False))
    expect.equal("2002 holds no page elsewhere", len(D.RUNS[2002].removed), 0)
    argv, err = sys.argv, io.StringIO()
    try:
        sys.argv = ["text_layer_diff.py", "--check"]
        with contextlib.redirect_stderr(err):
            try:
                D.main()
                code = 0
            except SystemExit as e:
                code = e.code
    finally:
        sys.argv = argv
    expect.equal("no --edition is a usage error", (code, "--edition" in err.getvalue()), (2, True))


def _span(text: str, x0: float, y0: float, size: float = 10.0):
    return D.text_layer.Span(text, "Cambria", size, x0, y0, x0 + 4.5 * len(text), y0 + size)


def _row(words: str, x0: float, y0: float, size: float = 10.0) -> list:
    """One printed row: its words left to right, a space's width apart."""
    out = []
    for w in words.split():
        out.append(_span(w, x0, y0, size))
        x0 = out[-1].x1 + 3.0
    return out


def case_22_a_converted_page_is_read_as_its_converter_read_it(expect):
    """2002 (kb/Work PB4813): the running header (the edition line and the clause title) and the footer (the folio and the
    copyright line) are dropped by text_layer.py's own rule, the per-copy stamp with them; the words are read in printed
    rows top to bottom, so a general format the layer streams at the page's end is read at its place; a two-column page
    (the index) is read column by column."""
    page = (_row("ISO/IEC 1989:2002(E)", 56.7, 29.8) + _row("Terms and Definitions", 56.7, 43.0)   # the running header
            + _row("the file is", 56.7, 300.0)
            + _row("8", 56.7, 755.7) + _row("©ISO/IEC 2002 - All rights reserved", 390.9, 755.7)  # the footer
            + _row("open", 56.7, 320.0)
            + _row("FACTORY. IMPLEMENTS", 56.7, 200.0)                                       # a format streamed last
            + _row("Copyright by INCITS. Licensed to X. Downloaded 1. Copying and networking prohibited.", 56.7, 772.7, 8.0))
    expect.equal("furniture and stamp dropped, rows in printed order", D.converted_words(page, 612.0, 792.0),
                 "FACTORY. IMPLEMENTS the file is open".split())
    boxed = [_span("adopted", 56.7, 300.0), _span("ii", 56.7, 743.7), _span("©", 80.0, 743.7), _span("ITIC", 95.0, 743.7),
             _span("2003", 130.0, 743.7)]
    expect.equal("a boxed page's lowest copyright row is its footer", D.converted_words(boxed, 612.0, 792.0), ["adopted"])
    expect.equal("a folio-like number in the body stays", D.converted_words([_span("12", 56.7, 300.0)], 612.0, 792.0), ["12"])
    two = [_span(w, x, y) for y, (left, right) in zip((100.0, 120.0, 140.0), (("alpha", "delta"), ("beta", "epsilon"),
                                                                               ("gamma", "zeta")))
           for w, x in ((left, 56.7), (right, 340.0))]
    expect.equal("two columns, read column by column", D.converted_words(two, 612.0, 792.0),
                 "alpha beta gamma delta epsilon zeta".split())


def case_23_markdown_markup_is_no_part_of_a_word(expect):
    """A character reference is decoded (2002 indents with `&emsp;`, 1096 of them; 1985 writes `&#42;` for `*`) and a hard
    line break (2002 ends 3,484 lines with `\\`) belongs to no word: neither is a difference from the print."""
    expect.equal("&emsp; is a space", D.words_of_markdown("&emsp;&emsp;Alphabetic class"), ["Alphabetic", "class"])
    expect.equal("a hard break", D.words_of_markdown("the group item\\"), ["the", "group", "item"])
    expect.equal("an escaped backslash at the end is a backslash", D.words_of_markdown("a \\\\"), ["a", "\\"])
    expect.equal("&lt; and &gt; are text, never a tag", D.words_of_markdown("a &lt;b&gt; c"), ["a", "<b>", "c"])
    expect.equal("a code point in angle brackets", D.words_of_markdown("(&lt;U1EA8&gt;,&lt;U1EA9&gt;);"),
                 ["(<U1EA8>,<U1EA9>);"])
    expect.equal("a real tag is markup", D.words_of_markdown("<u>READ</u> file"), ["READ", "file"])
    expect.equal("&#42; is a printed asterisk", D.words_of_markdown("Valid/3b&#42;"), ["Valid/3b*"])
    expect.equal("no difference left", _classes("the file is open", "&emsp;the file is\\\nopen"), [])
    expect.equal("an escaped asterisk is the printed one", D.words_of_markdown("| -128 [-2\\*\\*7] | argument\\* |"),
                 ["-128", "[-2**7]", "argument*"])
    expect.equal("an unescaped asterisk is emphasis", D.words_of_markdown("**bold** word"), ["bold", "word"])
    expect.equal("an escaped pipe is no cell edge", D.words_of_markdown("| a\\|b |"), ["a|b"])
    expect.equal("a word of a letter outside ASCII is a word", D.words_of_markdown("characters such as é."),
                 ["characters", "such", "as", "é."])



def case_24_the_markdown_is_read_as_it_renders(expect):
    """kb/Work PB6764: an inline tag is no space (`<u>SECTION</u>.` is `SECTION.`, 17+ rows on 2002), an asterisk opens
    emphasis only with its closing run (`*&gt;The` is the printed comment `*>The`), a figure is an HTML block where Markdown
    is not read (`>>compiler-instruction` is no block quote there), and an HTML comment renders nothing (1985's blank-page
    notes, p2 to p708)."""
    expect.equal("an inline tag keeps its period", D.words_of_markdown("<u>PROCEDURE</u> <u>DIVISION</u>."),
                 ["PROCEDURE", "DIVISION."])
    expect.equal("an inline tag inside a word", D.words_of_markdown("{ >><u>WHEN</u> x"), ["{", ">>WHEN", "x"])
    expect.equal("a subscript is set on its word", D.words_of_markdown("(operand-1<sub>n</sub>)"), ["(operand-1n)"])
    expect.equal("a block tag separates", D.words_of_markdown("shall<br>shall not"), ["shall", "shall", "not"])
    expect.equal("a comment marker is no emphasis", D.words_of_markdown("*&gt;The comment"), ["*>The", "comment"])
    expect.equal("paired emphasis is markup", D.words_of_markdown("**bold** and *it* x"), ["bold", "and", "it", "x"])
    expect.equal("nested emphasis", D.words_of_markdown("**a *b* c**"), ["a", "b", "c"])
    expect.equal("a figure keeps its >>", D.words_of_markdown(">>compiler-instruction", figure=True), [">>compiler-instruction"])
    expect.equal("outside a figure > opens a block quote", D.words_of_markdown("> quoted"), ["quoted"])
    expect.equal("a figure keeps its asterisks", D.words_of_markdown("(XCOUNTER * 2) *", figure=True),
                 ["(XCOUNTER", "*", "2)", "*"])
    text = ("## Page 2\n\n<!-- This page is intentionally blank. -->\n\n## Page 3\n\nthe file <!-- a note --> is open\n"
            "<!-- a note\nover two lines -->\nof the name\n")
    pages = D.markdown_pages(text)
    expect.equal("a comment-only page has no words", pages[2], [])
    expect.equal("comments on a line and over lines are no words", [w for w, _, _ in pages[3]],
                 "the file is open of the name".split())
    expect.equal("the line numbers stand", [n for _, _, n in pages[3]][-1], 10)
    expect.equal("a period beside its tag is no difference", _classes("the file is open.", "the file is <u>open</u>."), [])


def case_25_a_typeset_row_is_read_with_its_touching_punctuation(expect):
    """kb/Work PB6764: the 2002 layer sets a comma, a colon or `>>` as a span of its own that touches its word (a gap of
    0.01 font sizes or less: p21 `technology` `,`, p31 `orientation)` `:`): the row's spans are joined where the page sets
    no space (`text_layer.set_apart` at `PRINTED_GAP`), so the word keeps its punctuation; a missed space of the converter
    (`thatTYPEDEF`, a gap of 0.098) stays a space."""
    word = _span("technology", 56.7, 300.0)
    comma = D.text_layer.Span(",", "Univers", 10.0, word.x1 - 0.03, 300.0, word.x1 + 2.0, 310.0)
    spans = [word, comma, _span("Subcommittee", comma.x1 + 3.0, 300.0)]
    expect.equal("a touching comma is on its word", D.converted_words(spans, 612.0, 792.0), ["technology,", "Subcommittee"])
    that = _span("that", 56.7, 300.0)
    spans = [that, D.text_layer.Span("TYPEDEF", "Univers", 10.0, that.x1 + 0.98, 300.0, that.x1 + 40.0, 310.0)]
    expect.equal("a narrow word gap is a space", D.converted_words(spans, 612.0, 792.0), ["that", "TYPEDEF"])
    expect.equal("the converter's own gap is wider", D.text_layer.set_apart(spans), "thatTYPEDEF")
    expect.equal("the converter's row text is unchanged", D.text_layer.join_spans(spans), "thatTYPEDEF")
    words = [(w, False, 3) for w in "defined by thatTYPEDEF clause".split()]
    lex = D.Lexicon.of(CORPUS)
    expect.equal("an OCR layer's spacing is noise", [r["class"] for r in D.classify_page(
        "defined by that TYPEDEF clause".split(), words, [], lex)], ["OCR-NOISE"])
    expect.equal("a typeset layer's spacing is the print's: a difference", [r["class"] for r in D.classify_page(
        "defined by that TYPEDEF clause".split(), words, [], lex, typeset=True)], ["UNEXPLAINED"])


def _spelled(p: str, m: str, corpus=CORPUS):
    return D.explain_spelling(p, m, D.Lexicon.of(list(corpus)))


def case_26_the_mechanical_spellings_are_each_a_class(expect):
    """kb/Work PB6764, PB6135: a compatibility ligature (NFKC), a dot leader run into its word or page number, and a
    printed line-end hyphen the Markdown keeps in its own vocabulary are each a class a reader can audit; anything else
    that differs only in punctuation or case stays PUNCT or CASE."""
    expect.equal("a ligature", _spelled("speciﬁed", "specified")[0], "LIGATURE")
    expect.equal("a ligature and a period are not a ligature", _spelled("speciﬁed.", "specified")[0], "PUNCT")
    expect.equal("leader dots into a page number", _spelled(".149", "149")[0], "LEADER")
    expect.equal("leader dots into a page number and its comma", _spelled("..149,", "149,")[0], "LEADER")
    expect.equal("leader dots after an entry", _spelled("Association..", "Association")[0], "LEADER")
    expect.equal("leader dots the Markdown keeps", _spelled("Sentence", "Sentence......")[0], "LEADER")
    expect.equal("one period is a period", _spelled("Association.", "Association")[0], "PUNCT")
    expect.equal("one dot before a word is no leader", _spelled(".when", "when")[0], "PUNCT")
    corpus = CORPUS + ["data-name-2", "data-name-2", "char-acter", "character", "character"]
    joined = "data-name" + D.JOIN + "2"
    expect.equal("a line-end hyphen of the Markdown's vocabulary", _spelled(joined, "data-name-2", corpus)[0], "LINE-END-HYPHEN")
    expect.equal("the same join read as a soft hyphen is no difference", _spelled("char" + D.JOIN + "acter", "character", corpus), None)
    kept = _spelled("char" + D.JOIN + "acter", "char-acter", corpus)
    expect.equal("a kept hyphen whose joined form the Markdown spells stays PUNCT", kept[0], "PUNCT")
    expect.equal("and says why", "vocabulary does not hold" in kept[1], True)
    once = _spelled("general" + D.JOIN + "purpose", "general-purpose", corpus + ["general-purpose"])
    expect.equal("a compound spelled once whose continuation is no word of its own stays PUNCT", once[0], "PUNCT")
    compound = _spelled("general" + D.JOIN + "purpose", "general-purpose", corpus + ["general-purpose", "purpose"])
    expect.equal("a compound spelled once, its joined form never, its continuation a word: kept", compound[0],
                 "LINE-END-HYPHEN")
    joined_too = _spelled("general" + D.JOIN + "purpose", "general-purpose",
                          corpus + ["general-purpose", "purpose", "generalpurpose"])
    expect.equal("a compound spelled once whose joined form the Markdown spells stays PUNCT", joined_too[0], "PUNCT")
    expect.equal("a hyphen beside a digit is never a soft one", _spelled("0250" + D.JOIN + "02A8,", "0250-02A8,")[0],
                 "LINE-END-HYPHEN")
    expect.equal("a hyphen beside a digit after a letter", _spelled("0D4A" + D.JOIN + "0D4D,", "0D4A-0D4D,")[0],
                 "LINE-END-HYPHEN")
    majority = corpus + ["file-name-3"] * 3 + ["filename-3"]
    expect.equal("the hyphenated form spelled more often than the joined one: kept",
                 _spelled("file" + D.JOIN + "name-3", "file-name-3", majority)[0], "LINE-END-HYPHEN")
    minority = corpus + ["file-name-3"] * 2 + ["filename-3"] * 2
    expect.equal("spelled no more often than the joined one: PUNCT",
                 _spelled("file" + D.JOIN + "name-3", "file-name-3", minority)[0], "PUNCT")
    both = _spelled("ﬁle-name" + D.JOIN + "2", "file-name-2", corpus + ["file-name-2", "file-name-2"])
    expect.equal("two rules take the first listed and name both", (both[0], "ligature" in both[1]), ("LINE-END-HYPHEN", True))
    expect.equal("a case difference", _spelled("Section", "SECTION")[0], "CASE")
    expect.equal("a leader whose first dot the layer reads on the word", D.join_leaders(["Function.", "....", "A-35"]),
                 ["Function.....", "A-35"])
    expect.equal("a leader after a word that took no dot stays apart", D.join_leaders(["Function", "....", "A-35"]),
                 ["Function", "....", "A-35"])
    rows = _rows("the speciﬁed file is open", "the specified file is open")
    expect.equal("the row is classed and the PDF word shown as printed", [(r["class"], r["pdf"]) for r in rows],
                 [("LIGATURE", "speciﬁed")])
    rows = _rows("the data-name- 1 is open", "the data-name-1 is open")
    expect.equal("a line-end hyphen row shows the printed hyphen", [(r["class"], r["pdf"]) for r in rows],
                 [("LINE-END-HYPHEN", "data-name-1")])


def _verdict(row: dict, verdict: str = "LAYER-ERROR", rows: int = 1, page: int = 5, **extra) -> dict:
    return {"page": page, "key": D.row_key(row), "pdf": row["pdf"], "md": row["md"], "rows": rows, "verdict": verdict,
            "evidence": ["the print agrees with the Markdown"], **extra}


def case_27_a_readers_verdict_explains_its_rows_by_content(expect):
    """kb/Work PB6135, PB6764: a verdict is keyed to the row's own words (page and a digest of its text-layer and Markdown
    words), never to its index or line, so an edit above it moves nothing; a verdict that matches another number of rows
    than it judged is STALE and reported, never dropped; a repaired Markdown error measured again is reported; a word
    that is no verdict, or an AMENDMENT with no C-number, is fatal."""
    pdf, md = "the file is open of the name", "the file is open or the name"
    row = _rows(pdf, md)[0]
    expect.equal("the planted row is open", row["class"], "UNEXPLAINED")
    moved = _rows(pdf, "\n\n\n" + md)[0]
    expect.equal("the key ignores the line", (moved["line"] != row["line"], D.row_key(moved) == D.row_key(row)), (True, True))
    measured = {5: _rows(pdf, md)}
    expect.equal("a matching verdict leaves nothing to report", D.apply_verdicts(measured, [_verdict(row)]), [])
    got = measured[5][0]
    expect.equal("the row is READ-EXPLAINED with its verdict and evidence",
                 (got["class"], got["read_class"], got["verdict"], got["evidence"]),
                 ("READ-EXPLAINED", "UNEXPLAINED", "LAYER-ERROR", ["the print agrees with the Markdown"]))
    amended = {5: _rows(pdf, md)}
    D.apply_verdicts(amended, [_verdict(row, "AMENDMENT", c_numbers=["C177"])])
    expect.equal("an AMENDMENT carries its C-number", amended[5][0]["c_numbers"], ["C177"])
    stale = D.apply_verdicts({5: _rows(pdf, "the file is open nor the name")}, [_verdict(row)])
    expect.equal("a verdict whose row changed is STALE", (len(stale), "STALE" in stale[0]), (1, True))
    twice = {5: _rows(pdf, md) + _rows(pdf, md)}
    expect.equal("a verdict that judged one row of two is STALE", len(D.apply_verdicts(twice, [_verdict(row)])), 1)
    expect.equal("a page not measured checks none", D.apply_verdicts({6: _rows(pdf, md)}, [_verdict(row)]), [])
    explained = {5: _rows("the Association.. is open", "the Association is open")}
    expect.equal("the row a rule explains", [r["class"] for r in explained[5]], ["LEADER"])
    expect.equal("a verdict explains only a row a reader owes", len(D.apply_verdicts(explained, [_verdict(explained[5][0])])), 1)
    owed = {5: _rows("the file is open", "the file is open.")}
    D.apply_verdicts(owed, [_verdict(owed[5][0])])
    expect.equal("a punctuation row is owed and a verdict explains it", (owed[5][0]["class"], owed[5][0]["read_class"]),
                 ("READ-EXPLAINED", "PUNCT"))
    back = D.apply_verdicts({5: _rows(pdf, md)}, [_verdict(row, D.REPAIRED, rows=0)])
    expect.equal("a repaired Markdown error measured again", (len(back), "repaired" in back[0]), (1, True))
    expect.equal("a repaired error not measured again", D.apply_verdicts({5: []}, [_verdict(row, D.REPAIRED, rows=0)]), [])
    import json as _json
    import pathlib as _pathlib
    import tempfile as _tempfile
    with _tempfile.TemporaryDirectory() as tmp:
        bad = _pathlib.Path(tmp) / "v.json"
        for label, record in (("an unknown verdict", _verdict(row, "PROBABLY-FINE")),
                              ("an AMENDMENT with no C-number", _verdict(row, "AMENDMENT"))):
            bad.write_text(_json.dumps({"records": [record]}), encoding="utf-8", newline="\n")
            old, D.REPO = D.REPO, _pathlib.Path(tmp)
            try:
                D.read_verdicts(bad)
                code = 0
            except SystemExit as e:
                code = 1 if e.code else 0
            finally:
                D.REPO = old
            expect.equal(f"{label} is fatal", code, 1)
    for edition, run in D.RUNS.items():
        records = D.read_verdicts(run.verdicts)
        expect.equal(f"{edition}: the committed verdicts are keyed by content", all("key" in r and "index" not in r
                                                                                    for r in records), True)


def case_28_require_zero_counts_what_a_reader_still_owes(expect):
    """PB6051's close: every row of an OPEN class (PUNCT, CASE, UNCOVERED, LIKELY-ERROR, UNEXPLAINED) and every Amendment
    entry not located is left for a reader; a READ-EXPLAINED row or a rule's class is not."""
    result = {"edition": 1985, "amendment_entries_not_located": 2,
              "pages": {"5": {"counts": {"READ-EXPLAINED": 4, "LEADER": 3, "PUNCT": 1}}, "6": {"counts": {"CASE": 1}}}}
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        left = D.verdict(result)
    expect.equal("left for a reader", left, 4)
    expect.equal("the verdict line names it", "left for a reader: 4, the rows on 2 page(s)" in out.getvalue(), True)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
