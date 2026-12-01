# This lab's own checks. check.py runs this file in its own globals, so
# wants(), command(), kubectl_result(), as_student() and NAMESPACE are
# available here. kubectl runs as student, with student's kubeconfig.
import hashlib
import json
import platform
from pathlib import Path

KIND = Path('/usr/local/bin/kind')
# The published SHA-256 of the kind v0.31.0 binaries (https://github.com/kubernetes-sigs/kind/releases/download/v0.31.0).
PINNED = {
    'x86_64': 'eb244cbafcc157dff60cf68693c14c9a75c4e6e6fedaf9cd71c58117cb93e3fa',
    'aarch64': '8e1014e87c34901cc422a1445866835d1e666f2a61301c27e722bdeab5a1f7e4',
}
CLUSTER_NAME = 'first'
NODES = {'first-control-plane', 'first-worker'}
IMAGE = 'kindest/node:v1.35.0'


def kind(*args):
    return as_student('kind', *args, success=False)


if wants('kind-installed'):
    assert KIND.is_file(), 'Install kind as /usr/local/bin/kind'
    digest = hashlib.sha256(KIND.read_bytes()).hexdigest()
    assert digest == PINNED.get(platform.machine()), '/usr/local/bin/kind is not the published kind v0.31.0 binary for this machine'
    version = kind('version')
    assert version.returncode == 0, 'student cannot run kind'
    assert version.stdout.split()[1:2] == ['v0.31.0'], 'kind version does not report v0.31.0'

if wants('cluster-created'):
    clusters = kind('get', 'clusters')
    assert clusters.returncode == 0 and CLUSTER_NAME in clusters.stdout.split(), 'kind get clusters, run as student, does not list first'
    nodes = kind('get', 'nodes', '--name', CLUSTER_NAME)
    assert set(nodes.stdout.split()) == NODES, 'The cluster first must have exactly the nodes first-control-plane and first-worker'
    image = command(['sudo', 'docker', 'image', 'inspect', '--format', '{{.Id}}', IMAGE], success=False)
    assert image.returncode == 0, f'The image {IMAGE} is missing'
    for name in sorted(NODES):
        state = command(['sudo', 'docker', 'inspect', '--format', '{{.State.Running}} {{.Image}}', name], success=False)
        assert state.returncode == 0, f'The container {name} is missing'
        running, image_id = state.stdout.split()
        assert running == 'true', f'The container {name} is not running'
        assert image_id == image.stdout.strip(), f'The container {name} does not run {IMAGE}'

if wants('nodes-ready'):
    result = kubectl_result('--context', 'kind-first', 'get', 'nodes', '-o', 'json')
    assert result.returncode == 0, 'kubectl, run as student, cannot reach the context kind-first'
    items = json.loads(result.stdout)['items']
    assert len(items) == 2, 'The cluster must have two nodes'
    for node in items:
        name = node['metadata']['name']
        ready = [c for c in node['status'].get('conditions', []) if c['type'] == 'Ready']
        assert ready and ready[0]['status'] == 'True', f'The node {name} is not Ready'
        assert node['status']['nodeInfo']['kubeletVersion'] == 'v1.35.0', f'The node {name} does not run Kubernetes v1.35.0'
    namespace = kubectl_result('--context', 'kind-first', 'get', 'namespace', NAMESPACE)
    assert namespace.returncode == 0, f'Create the namespace {NAMESPACE} in the cluster first'
