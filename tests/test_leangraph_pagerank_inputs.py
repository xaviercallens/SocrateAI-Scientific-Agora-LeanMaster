"""Input checks of leangraph.algorithms.compute_pagerank (damping and max_iter)."""

import sys
from pathlib import Path

import pytest

REPO = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO))

from leangraph.algorithms import compute_pagerank  # noqa: E402
from leangraph.types import DeclType, EdgeKind, GraphEdge, GraphNode  # noqa: E402


def small_graph():
    nodes = {k: GraphNode(id=k, name=k, module="M", decl_type=DeclType.THEOREM) for k in "abc"}
    edges = [GraphEdge("a", "c", EdgeKind.PROOF), GraphEdge("b", "c", EdgeKind.PROOF)]
    return nodes, edges


@pytest.mark.parametrize("damping", [-0.1, 1.5])
def test_damping_outside_the_unit_interval_is_refused(damping):
    nodes, edges = small_graph()
    with pytest.raises(ValueError):
        compute_pagerank(nodes, edges, damping=damping)


@pytest.mark.parametrize("max_iter", [0, -3])
def test_max_iter_below_one_is_refused(max_iter):
    nodes, edges = small_graph()
    with pytest.raises(ValueError):
        compute_pagerank(nodes, edges, max_iter=max_iter)


def test_default_call_still_ranks_the_sink_first():
    nodes, edges = small_graph()
    rank = compute_pagerank(nodes, edges)
    assert abs(sum(rank.values()) - 1.0) < 1e-9
    assert rank["c"] > rank["a"] == rank["b"]
