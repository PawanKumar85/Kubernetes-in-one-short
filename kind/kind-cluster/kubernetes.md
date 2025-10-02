# 📘 Kubernetes Controllers Cheat Sheet

A practical reference for all major Kubernetes workload controllers, with YAML examples and essential commands.

---

## 1️⃣ Namespace

Namespaces logically isolate resources in a cluster.

**namespace.yml**
```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: nginx
```

**Commands**
```sh
kubectl apply -f namespace.yml
kubectl get ns
kubectl describe ns nginx
kubectl delete -f namespace.yml
kubectl create namespace nginx
kubectl get namespaces
kubectl describe namespace nginx
kubectl delete namespace nginx
```

---

## 2️⃣ Pod

A Pod is the smallest deployable unit in Kubernetes.

**pod.yml**
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: nginx-pod
  namespace: nginx
  labels:
    app: nginx
spec:
  containers:
  - name: nginx
    image: nginx:latest
    ports:
    - containerPort: 80
```

**Commands**
```sh
kubectl apply -f pod.yml
kubectl get pods -n nginx
kubectl describe pod nginx-pod -n nginx
kubectl logs nginx-pod -n nginx
kubectl exec -it nginx-pod -n nginx -- /bin/bash
kubectl delete -f pod.yml
```

---

## 3️⃣ ReplicaSet

Ensures a fixed number of identical Pods are running.

**replicaset.yml**
```yaml
apiVersion: apps/v1
kind: ReplicaSet
metadata:
  name: nginx-replicaset
  namespace: nginx
spec:
  replicas: 2
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
    spec:
      containers:
      - name: nginx
        image: nginx:latest
        ports:
        - containerPort: 80
```

**Commands**
```sh
kubectl apply -f replicaset.yml
kubectl get rs -n nginx
kubectl get pods -n nginx
kubectl describe rs nginx-replicaset -n nginx
kubectl scale rs/nginx-replicaset -n nginx --replicas=3
kubectl delete -f replicaset.yml
```

---

## 4️⃣ Deployment

Manages ReplicaSets, provides rolling updates and rollbacks.

**deployment.yml**
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-deployment
  namespace: nginx
spec:
  replicas: 3
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
    spec:
      containers:
      - name: nginx
        image: nginx:1.19
        ports:
        - containerPort: 80
```

**Commands**
```sh
kubectl apply -f deployment.yml
kubectl get deployments -n nginx
kubectl get pods -n nginx
kubectl describe deployment nginx-deployment -n nginx
kubectl scale deployment/nginx-deployment -n nginx --replicas=3
kubectl set image deployment/nginx-deployment -n nginx nginx=nginx:1.21
kubectl rollout status deployment/nginx-deployment -n nginx
kubectl rollout history deployment/nginx-deployment -n nginx
kubectl rollout undo deployment/nginx-deployment -n nginx
kubectl delete -f deployment.yml
```

---

## 5️⃣ StatefulSet

Used for **stateful applications** like databases. Provides stable network IDs and persistent storage.

**statefulset.yml**
```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: mysql-db
  namespace: nginx
spec:
  serviceName: "mysql"
  replicas: 2
  selector:
    matchLabels:
      app: mysql
  template:
    metadata:
      labels:
        app: mysql
    spec:
      containers:
      - name: mysql
        image: mysql:5.7
        ports:
        - containerPort: 3306
        env:
        - name: MYSQL_ROOT_PASSWORD
          value: "password"
  volumeClaimTemplates:
  - metadata:
      name: mysql-pvc
    spec:
      accessModes: [ "ReadWriteOnce" ]
      resources:
        requests:
          storage: 1Gi
```

**Commands**
```sh
kubectl apply -f statefulset.yml
kubectl get statefulsets -n nginx
kubectl get pods -n nginx -o wide
kubectl describe statefulset mysql-db -n nginx
kubectl delete -f statefulset.yml
```

---

## 6️⃣ DaemonSet

Ensures a copy of a Pod runs on all (or some) nodes. Useful for cluster-wide agents (monitoring, logging).

**daemonset.yml**
```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: node-monitor
  namespace: nginx
spec:
  selector:
    matchLabels:
      app: monitor
  template:
    metadata:
      labels:
        app: monitor
    spec:
      containers:
      - name: monitor
        image: busybox
        command: ["sh", "-c", "while true; do echo Monitoring...; sleep 10; done"]
```

**Commands**
```sh
kubectl apply -f daemonset.yml
kubectl get daemonsets -n nginx
kubectl get pods -n nginx -o wide
kubectl describe daemonset node-monitor -n nginx
kubectl delete -f daemonset.yml
```

---

## 7️⃣ Job

Runs a task to completion (batch job).

**job.yml**
```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: hello-job
  namespace: nginx
spec:
  template:
    spec:
      containers:
      - name: hello
        image: busybox
        command: ["echo", "Hello Kubernetes"]
      restartPolicy: Never
  backoffLimit: 4
```

**Commands**
```sh
kubectl apply -f job.yml
kubectl get jobs -n nginx
kubectl get pods -n nginx
kubectl logs job/hello-job -n nginx
kubectl describe job hello-job -n nginx
kubectl delete -f job.yml
```

---

## 8️⃣ CronJob

Schedules jobs like Linux cron.

**cronjob.yml**
```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: hello-cron
  namespace: nginx
spec:
  schedule: "*/1 * * * *"   # runs every minute
  jobTemplate:
    spec:
      template:
        spec:
          containers:
          - name: hello
            image: busybox
            command: ["echo", "Hello from CronJob!"]
          restartPolicy: Never
```

**Commands**
```sh
kubectl apply -f cronjob.yml
kubectl get cronjobs -n nginx
kubectl get jobs -n nginx
kubectl get pods -n nginx
kubectl describe cronjob hello-cron -n nginx
kubectl delete -f cronjob.yml
```

---

## ✅ Summary Table

| Controller   | Use Case                        | Scaling | Update Strategy | Stable ID | Persistent Storage |
|--------------|---------------------------------|---------|-----------------|-----------|--------------------|
| Namespace    | Resource isolation              |   -     |       -         |     -     |         -          |
| Pod          | Single container(s)             |   -     |       -         |     -     |         -          |
| ReplicaSet   | Fixed # of identical Pods       |   ✔     |   Manual        |     -     |         -          |
| Deployment   | Rolling updates, rollback       |   ✔     |   Automated     |     -     |         -          |
| StatefulSet  | Stateful apps (DBs, queues)     |   ✔     |   Ordered       |   ✔       |        ✔           |
| DaemonSet    | 1 Pod per node (agents)         |   -     |   Rolling       |     -     |         -          |
| Job          | Run to completion (batch)       |   -     |       -         |     -     |         -          |
| CronJob      | Scheduled jobs                  |   -     |       -         |     -     |         -          |

---
## 🦾 Difference between Job and CronJob in Kubernete

| Feature        | **Job**                                              | **CronJob**                                                    |
| -------------- | ---------------------------------------------------- | -------------------------------------------------------------- |
| **Purpose**    | Runs a task **once** (or until completion).          | Runs tasks **on a schedule** like a cron job in Linux.         |
| **Execution**  | Starts immediately after creation.                   | Starts only according to the defined schedule (`cron` format). |
| **Use case**   | Data migration, batch processing, one-time tasks.    | Backups, report generation, recurring cleanups.                |
| **Scheduling** | No scheduling, just runs and finishes.               | Uses `schedule: "* * * * *"` cron syntax.                      |
| **Lifecycle**  | Ends after successful completion (unless restarted). | Keeps creating new **Job objects** at defined intervals.       |

Perfect 👍 Let’s build clear **notes** on Kubernetes **Storage** concepts, like a mini-README for you.

---

## 1. **Storage in Kubernetes**

* Kubernetes pods are **ephemeral** → if pod dies, data inside is lost.
* To persist data, Kubernetes provides **Persistent Volumes (PV)** and **Persistent Volume Claims (PVC)**.
* Storage is managed at **cluster level**, not per pod.

---

## 2. **Persistent Volume (PV)**

* A **PV** is a piece of storage in the cluster.
* It’s **cluster resource**, like a node.
* Created by **admin**.
* It defines storage details (size, access mode, storage class, backend).

### Example: PV

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: local-pv
spec:
  capacity:
    storage: 1Gi
  accessModes:
    - ReadWriteOnce   # only one node can mount
  storageClassName: local-storage
  hostPath:          # local dir (not for production)
    path: /mnt/data
  persistentVolumeReclaimPolicy: Retain
```

---

## 3. **Persistent Volume Claim (PVC)**

* A **PVC** is a request for storage by a user.
* Pods **don’t use PVs directly**, they use **PVCs**.
* Kubernetes matches PVC → PV based on **storageClassName, size, and access modes**.

### Example: PVC

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: local-pvc
  namespace: nginx
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
  storageClassName: local-storage
```

---

## 4. **StorageClass**

* Defines **how PVs are dynamically created**.
* Useful for cloud providers (EBS, GCE PD, Azure Disk).
* Each **StorageClass** has a **provisioner** that tells Kubernetes how to create storage.

### Example: StorageClass

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: standard
provisioner: kubernetes.io/aws-ebs   # AWS EBS provisioner
parameters:
  type: gp2
reclaimPolicy: Delete
volumeBindingMode: Immediate
```

---

## 5. **Pod using PVC**

* Once PVC is bound → Pods mount PVC as a volume.

### Example: Pod with PVC

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: nginx-pod
  namespace: nginx
spec:
  containers:
  - name: nginx
    image: nginx
    volumeMounts:
    - mountPath: /var/www/html
      name: storage
  volumes:
  - name: storage
    persistentVolumeClaim:
      claimName: local-pvc
```

---

## 6. **Lifecycle**

1. **Admin** creates PV (or SC for dynamic provisioning).
2. **User** creates PVC.
3. Kubernetes matches PVC → PV.
4. Pod mounts PVC → gets persistent storage.
5. If Pod dies/restarts → Data persists.

---

## 7. **Commands**

```bash
# Get storage resources
kubectl get pv
kubectl get pvc -n <namespace>
kubectl get sc

# Delete
kubectl delete pv <pv-name>
kubectl delete pvc <pvc-name> -n <namespace>
kubectl delete sc <sc-name>
```

---

✅ **Quick Analogy:**

* **PV** = actual disk
* **PVC** = request for disk
* **StorageClass** = template to dynamically create disks
* **Pod** = uses PVC for its data


---

# 📊 Difference Between PV, PVC, and StorageClass

| Feature          | **Persistent Volume (PV)**                            | **Persistent Volume Claim (PVC)**                       | **StorageClass (SC)**                                       |
| ---------------- | ----------------------------------------------------- | ------------------------------------------------------- | ----------------------------------------------------------- |
| **Definition**   | Actual physical/disk storage resource in cluster.     | A request for storage by user/application.              | Template to dynamically create PVs when PVCs are requested. |
| **Created By**   | Cluster Admin                                         | Developer/User                                          | Cluster Admin                                               |
| **Scope**        | Cluster-wide resource                                 | Namespaced resource                                     | Cluster-wide resource                                       |
| **Binding**      | Can bind to a PVC if requirements match.              | Binds to an available PV (or triggers SC to provision). | Dynamically provisions PVs when PVCs request it.            |
| **Contains**     | Storage size, access mode, path/disk, reclaim policy. | Requested size, access mode, storage class name.        | Provisioner type (AWS EBS, GCP PD, Azure Disk, NFS, etc.)   |
| **Provisioning** | Static (created manually).                            | Claims resources from PV or SC.                         | Enables **dynamic** provisioning of PVs.                    |
| **Lifecycle**    | Independent of Pods.                                  | Exists until user deletes it.                           | Exists until deleted by Admin.                              |
| **Example**      | A 10Gi AWS EBS volume.                                | "I need 10Gi storage with RWO."                         | "Create EBS volumes of type gp2 dynamically."               |

---

# 📂 Quick Example Flow

1. **Admin** creates a **StorageClass** → defines how to create disks.
2. **User** creates a **PVC** → requests storage with SC.
3. Kubernetes automatically provisions a **PV** using the SC.
4. Pod mounts the **PVC** → data persists even if pod restarts.

---

✅ Shortcut to remember:

* **PV = Supply (Disk)**
* **PVC = Demand (Request)**
* **SC = Factory (Auto-create disks)**

---

