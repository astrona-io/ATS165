# This lab's own checks. check.py runs this file in its own globals, so
# wants(), kubectl(), kubectl_result() and get() are available here.
import json

NGINX = 'docker.io/library/nginx:1.30.8-alpine'


def control_plane_pod(component):
    items = json.loads(kubectl('-n', 'kube-system', 'get', 'pods', '-l', f'component={component}', '-o', 'json'))['items']
    assert items, f'No {component} pod found in kube-system'
    return items[0]


if wants('pod-scheduled'):
    result = kubectl_result('-n', NAMESPACE, 'get', 'pod', 'waiting', '-o', 'json')
    assert result.returncode == 0, 'The pod waiting must exist'
    pod = json.loads(result.stdout)
    assert pod['spec'].get('schedulerName') == 'default-scheduler', 'The pod waiting must use the default scheduler'
    assert [c['image'] for c in pod['spec']['containers']] == [NGINX], f'The pod waiting must run one container with {NGINX}'
    assert pod['spec'].get('nodeName'), 'The pod waiting has no node yet'
    assert pod['status'].get('phase') == 'Running', 'The pod waiting is not Running yet'
    ready = [c for c in pod['status'].get('conditions', []) if c['type'] == 'Ready']
    assert ready and ready[0]['status'] == 'True', 'The pod waiting is not ready yet'
if wants('report-written'):
    result = kubectl_result('-n', NAMESPACE, 'get', 'configmap', 'control-plane-report', '-o', 'json')
    assert result.returncode == 0, 'Create the ConfigMap control-plane-report'
    data = json.loads(result.stdout).get('data') or {}
    etcd = control_plane_pod('etcd')['spec']['containers'][0]['image']
    assert data.get('etcd-image', '').strip() == etcd, 'etcd-image must be the image of the etcd pod'
    command = control_plane_pod('kube-apiserver')['spec']['containers'][0]['command']
    cidr = [flag.split('=', 1)[1] for flag in command if flag.startswith('--service-cluster-ip-range=')]
    assert cidr, 'The API server has no --service-cluster-ip-range flag'
    assert data.get('service-cidr', '').strip() == cidr[0], 'service-cidr must be the --service-cluster-ip-range of the API server'
