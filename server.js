const express = require('express');
const k8s = require('@kubernetes/client-node');
const cors = require('cors');
const path = require('path');

const app = express();
const port = 3000;

app.use(cors());
app.use(express.static(path.join(__dirname, 'public')));

// Initialize K8s client
const kc = new k8s.KubeConfig();
try {
    kc.loadFromDefault();
} catch (e) {
    console.error("Error loading kubeconfig:", e);
    // Fallback for in-cluster if needed, but default should work for local
}

const k8sApi = kc.makeApiClient(k8s.CoreV1Api);

app.get('/api/pods', async (req, res) => {
    try {
        // List pods from all namespaces
        const response = await k8sApi.listPodForAllNamespaces();
        const pods = response.body.items;

        const crashLoopPods = pods.filter(pod => {
            if (!pod.status || !pod.status.containerStatuses) return false;
            
            return pod.status.containerStatuses.some(status => 
                status.state.waiting && status.state.waiting.reason === 'CrashLoopBackOff' ||
                status.state.terminated && status.state.terminated.reason === 'Error' // Optional: include Error state too
            );
        }).map(pod => ({
            name: pod.metadata.name,
            namespace: pod.metadata.namespace,
            status: 'CrashLoopBackOff',
            restarts: pod.status.containerStatuses.reduce((acc, curr) => acc + curr.restartCount, 0),
            message: pod.status.containerStatuses.find(s => s.state.waiting?.reason === 'CrashLoopBackOff')?.state.waiting?.message || 'Container crashing',
            lastState: pod.status.containerStatuses[0].lastState
        }));

        res.json(crashLoopPods);
    } catch (err) {
        console.error('Error fetching pods (using mock data):', err.message);
        // Mock data for demonstration when cluster is unreachable
        res.json([
            {
                name: 'demo-crash-pod-1',
                namespace: 'default',
                status: 'CrashLoopBackOff',
                restarts: 5,
                message: 'Back-off 1m20s restarting failed container',
                lastState: { terminated: { exitCode: 1, reason: 'Error', finishedAt: new Date().toISOString() } }
            },
            {
                name: 'payment-service-x82',
                namespace: 'prod',
                status: 'CrashLoopBackOff',
                restarts: 12,
                message: 'Back-off 5m restarting failed container',
                lastState: { terminated: { exitCode: 137, reason: 'OOMKilled', finishedAt: new Date().toISOString() } }
            }
        ]);
    }
});

app.listen(port, () => {
    console.log(`Dashboard running at http://localhost:${port}`);
});
