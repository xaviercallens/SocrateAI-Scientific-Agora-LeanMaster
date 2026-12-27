"""Unit tests for leangraph.extractor.determine_cluster (module name and declaration name -> cluster label)."""

import sys
from pathlib import Path

import pytest

REPO = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO))

from leangraph.extractor import determine_cluster  # noqa: E402

# (module, declaration name, expected label): one row at least for every rule, in the order of the rules
CASES = [
    ("DoubleFieldTheory.GeneralizedGeometry", "eta_symm", "Generalized Geometry"),
    ("Demo.Core", "generalized_vector", "Generalized Geometry"),
    ("Demo.Core", "metric_invariant", "Generalized Geometry"),
    ("DoubleFieldTheory.CourantAlgebroid", "bracket", "Courant Algebroid"),
    ("Demo.Core", "jacobiator_vanishes", "Courant Algebroid"),
    ("DoubleFieldTheory.ActionCurvature", "action", "Curvature & Action"),
    ("Demo.Core", "ricci_flat", "Curvature & Action"),
    ("DoubleFieldTheory.TDuality", "swap", "T-Duality & Buscher"),
    ("Demo.Core", "buscher_rule", "T-Duality & Buscher"),
    ("DoubleFieldTheory.K3Topology", "betti", "K3 Surface & Kummer"),
    ("Demo.Core", "euler_char", "K3 Surface & Kummer"),
    ("DoubleFieldTheory.TorusMoonshine", "count", "Mathieu M24 Moonshine"),
    ("Demo.Core", "bps_index", "Mathieu M24 Moonshine"),
    ("StringTheoryFoundation.StringTheory.Swampland", "distance", "Frontier String Duality"),
    ("Corpus.NavierStokes", "energy", "OpenAI Navier-Stokes"),
    ("Corpus.FermatBridge", "level", "Fermat & Modular Forms"),
    ("Corpus.AtlasChart", "chart", "Meta ATLAS Geometry"),
    ("Corpus.TensorNetwork", "contract", "Quantum Tensor Networks"),
    ("Corpus.StatisticalLearning", "risk", "Statistical Learning"),
]


@pytest.mark.parametrize("module, name, expected", CASES)
def test_each_rule_gives_its_cluster(module, name, expected):
    assert determine_cluster(module, name) == expected


def test_default_cluster():
    assert determine_cluster("Demo.Core", "helper") == "Foundation Physics"


def test_matching_ignores_case():
    assert determine_cluster("DEMO.CORE", "RICCI_Flat") == "Curvature & Action"


def test_first_matching_rule_wins():
    # "metric" (first rule) and "k3" (fifth rule) both match: the earlier rule decides
    assert determine_cluster("Demo.Core", "k3_metric") == "Generalized Geometry"
    # the module matches the second rule, the name the first one
    assert determine_cluster("DoubleFieldTheory.CourantAlgebroid", "generalized_bracket") == "Generalized Geometry"
