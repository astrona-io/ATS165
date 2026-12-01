# This lab's own checks. check.py runs this file in its own globals, so
# wants(), kubectl(), kubectl_result(), get() and WORKER are available here.
import json

NGINX = 'docker.io/library/nginx:1.30.8-alpine'


def node(name):
    return json.loads(kubectl('get', 'node', name, '-o', 'json'))


def scout_running():
    result = kubectl_result('-n', NAMESPACE, 'get', 'pod', 'scout', '-o', 'json')
    assert result.returncode == 0, 'The pod scout must exist'
    pod = json.loads(result.stdout)
    assert pod['spec'].get('nodeSelector') == {'tier': 'edge'}, 'The pod scout must keep nodeSelector tier: edge'
    assert [c['image'] for c in pod['spec']['containers']] == [NGINX], f'The pod scout must run one container with {NGINX}'
    assert pod['spec'].get('nodeName') == WORKER, 'The pod scout must run on the worker node'
    assert pod['status'].get('phase') == 'Running', 'The pod scout is not Running yet'
    ready = [c for c in pod['status'].get('conditions', []) if c['type'] == 'Ready']
    assert ready and ready[0]['status'] == 'True', 'The pod scout is not ready yet'


if wants('scout-running'):
    assert node(WORKER)['metadata'].get('labels', {}).get('tier') == 'edge', 'The worker node needs the label tier=edge'
    scout_running()
if wants('worker-cordoned'):
    assert node(WORKER)['spec'].get('unschedulable') is True, 'Cordon the worker node'
    scout_running()
if wants('report-written'):
    result = kubectl_result('-n', NAMESPACE, 'get', 'configmap', 'node-report', '-o', 'json')
    assert result.returncode == 0, 'Create the ConfigMap node-report'
    data = json.loads(result.stdout).get('data') or {}
    info = node(WORKER)['status']['nodeInfo']
    assert data.get('runtime', '').strip() == info['containerRuntimeVersion'], 'runtime must be the container runtime version the worker reports'
    assert data.get('kubelet', '').strip() == info['kubeletVersion'], 'kubelet must be the kubelet version the worker reports'
