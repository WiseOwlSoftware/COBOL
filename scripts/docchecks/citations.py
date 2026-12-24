"""docchecks/citations.py — the citations a diagnostic prints for each edition agree with the standards' texts.

A rule cited for several editions names one rule of each. `scripts/spec/edition_cite_sites.py` compares the 2002 and 2014 slots of every call
that cites by edition with the chain of rules in the same words, and the calls of one rule with each other; what the texts justify is listed
with its reason in `scripts/spec/data/cite-agreement.json`. `audit_code_citations.py --agreement` prints the same findings alone.
"""
from __future__ import annotations

from pathlib import Path

from . import common  # first: it puts scripts/spec on sys.path
from .common import Check

import edition_cite_sites

#: A reading that finds fewer calls than this is a broken reading, never an agreement.
MIN_CALLS = 1000


def agreement_findings(root: Path) -> list[str]:
    calls = edition_cite_sites.read_calls(root)
    compared = sum(c.compared for c in calls)
    out = [] if compared >= MIN_CALLS else [f"only {compared} call(s) that cite by edition were compared: the reading is broken"]
    found = edition_cite_sites.findings(calls, edition_cite_sites.generated_chains(root), edition_cite_sites.read_exceptions())
    return out + [f"[{kind}] {site}: {message}" for kind, site, _cited, message in found]


CHECKS = (Check("CITATIONS BY EDITION agree with the texts and with each other", agreement_findings),)


def self_test() -> list[str]:
    return common.self_test_arms([("the agreement check reports each planted disagreement", edition_cite_sites.self_test(), True)])
