# ELK 9.0.3 on Nomad + Docker – Lab 2

This repository contains my work for the **second ELK lab**, where I run the ELK stack and Beats on **Nomad + Docker** instead of installing everything directly on Ubuntu.

The main goals:

- Run **Elasticsearch 9.0.3** and **Kibana 9.0.3** as **Nomad jobs** using the Docker driver.
- Put **Kibana behind Nginx** reverse proxy on port `8888` (also as a Nomad job).
- Run **Heartbeat, Metricbeat, Filebeat** as Nomad jobs (Docker containers).
- Send all metrics and logs to the same Elasticsearch instance.
- View data in Kibana using data views: `heartbeat-*`, `metricbeat-*`, `filebeat-*`.

> Note: This is a **lab / PoC**, not production.  
> Security (xpack) is disabled to keep the setup simple.

---

## 1. Environment

- OS: **Ubuntu Server 24.04** (single VPS)
- Orchestrator: **Nomad** (server + client on the same node)
- Container runtime: **Docker**
- ELK stack (Docker images):
  - `docker.elastic.co/elasticsearch/elasticsearch:9.0.3`
  - `docker.elastic.co/kibana/kibana:9.0.3`
- Beats (Docker images, re-tagged locally):
  - `docker.elastic.co/beats/heartbeat:9.0.3` → `heartbeat-local:9.0.3`
  - `docker.elastic.co/beats/metricbeat:9.0.3` → `metricbeat-local:9.0.3`
  - `docker.elastic.co/beats/filebeat:9.0.3` → `filebeat-local:9.0.3`
- Reverse proxy: **Nginx** (`nginx:stable` image)

All Nomad jobs are stored under:

```text
~/nomad-jobs/
  elasticsearch-simple.nomad
  kibana.nomad
  nginx-kibana.nomad
  heartbeat.nomad
  metricbeat.nomad
  filebeat.nomad
```

## 2. Nomad + Docker configuration
### 2.1 Nomad config (/etc/nomad.d/nomad.hcl) (config/nomad/nomad.hcl)
Create Nomad.hcl file 

### 2.2 Enable and start Nomad
```bash
sudo systemctl enable --now nomad
nomad node status
nomad status
```

## 3. Elasticsearch (Nomad job, Docker)
For the lab I used a simple Elasticsearch job with bind-mount volume . Exposed on port 9200 on the VPS.
(jobs/elasticsearch.nomad)

```bash
nomad job run nomad-jobs/elasticsearch.nomad
nomad job status elasticsearch-simple

curl http://<VPS_IP>:9200/
```
should get a JSON response with cluster info.

Note: For persistent data, a bind volume i used:
/opt/elasticsearch-data:/usr/share/elasticsearch/data

## 4. Kibana (Nomad job, Docker)
Kibana runs as another Nomad service, connected to the same Elasticsearch. For simplicity, security is disabled.
(jobs/kibana.nomad)

### Run & test:
```bash
nomad job run nomad-jobs/kibana.nomad
nomad job status kibana

curl http://<VPS_IP>:5601
```

Then open Kibana in the browser:
http://<PUBLIC_IP>:5601

Note:No login is required because xpack security is disabled in this lab.

## 5. Nginx reverse proxy for Kibana (port 8888)
Nginx is also deployed as a Nomad job. It proxies external requests on 8888 to Kibana on 5601.

### 5.1 Nginx config on the host
File on the server: /opt/nginx-kibana/nginx.conf

### 5.2 Nomad job for Nginx
File: nomad-jobs/nginx-kibana.nomad on server

Run:
```bash
nomad job run nomad-jobs/nginx-kibana.nomad
nomad job status nginx-kibana
```
Now Kibana is available at:
http://<PUBLIC_IP>:8888

## 6. Heartbeat (Nomad job, Docker)
Heartbeat monitors:

Elasticsearch: http://<VPS_IP>:9200

Kibana: http://<VPS_IP>:5601

Nginx proxy: http://<VPS_IP>:8888

### 6.1 Heartbeat config on the host
File: /opt/heartbeat/heartbeat.yml on server

### 6.2 Heartbeat image and local tag
On the server:
```bash 
sudo docker pull docker.elastic.co/beats/heartbeat:9.0.3
sudo docker tag docker.elastic.co/beats/heartbeat:9.0.3 heartbeat-local:9.0.3
sudo docker images | grep heartbeat
```

### 6.3 Heartbeat Nomad job

File: nomad-jobs/heartbeat.nomad on server

Run:
```bash
nomad job run nomad-jobs/heartbeat.nomad
nomad job status heartbeat
```

Check indices:
```bash
curl "http://<VPS_IP>:9200/_cat/indices/heartbeat*?v"
```

## 7. Metricbeat (Nomad job, Docker)

Metricbeat collects system metrics (CPU, memory, disk, network) from the host and sends them to Elasticsearch.

### 7.1 Metricbeat config on the host

File: /opt/metricbeat/metricbeat.yml on server

### 7.2 Metricbeat image and local tag

```bash
sudo docker pull docker.elastic.co/beats/metricbeat:9.0.3
sudo docker tag docker.elastic.co/beats/metricbeat:9.0.3 metricbeat-local:9.0.3
sudo docker images | grep metricbeat
```
### 7.3 Metricbeat Nomad job
File: nomad-jobs/metricbeat.nomad on server

Run & check:
```bash
nomad job run nomad-jobs/metricbeat.nomad
nomad job status metricbeat

curl "http://<VPS_IP>:9200/_cat/indices/metricbeat*?v"
```

## 8. Filebeat (Nomad job, Docker)
Filebeat sends system logs from the host:

/var/log/syslog

/var/log/auth.log

### 8.1 Filebeat config on the host

File: /opt/filebeat/filebeat.yml on server

### 8.2 Filebeat image and local tag
```bash 
sudo docker pull docker.elastic.co/beats/filebeat:9.0.3
sudo docker tag docker.elastic.co/beats/filebeat:9.0.3 filebeat-local:9.0.3
sudo docker images | grep filebeat
```
### 8.3 Filebeat Nomad job
File: nomad-jobs/filebeat.nomad on server

Run & verify:
```bash
nomad job run nomad-jobs/filebeat.nomad
nomad job status filebeat

curl "http://<VPS_IP>:9200/_cat/indices/filebeat*?v"
```

## 9. Kibana data views & dashboards
### 9.1 Data views

In Kibana → Stack Management → Data Views:

Create these data views:

#### heartbeat-*

Index pattern: heartbeat-*

Time field: @timestamp

#### metricbeat-*

Index pattern: metricbeat-*

Time field: @timestamp

#### filebeat-*

Index pattern: filebeat-*

Time field: @timestamp

## 10. How to run everything after reboot (lab)

Make sure Nomad is enabled:
```bash 
sudo systemctl enable --now nomad
```
re-run jobs:

```bash
cd ~/nomad-jobs

nomad job run elasticsearch-simple.nomad
nomad job run kibana.nomad
nomad job run nginx-kibana.nomad
nomad job run heartbeat.nomad
nomad job run metricbeat.nomad
nomad job run filebeat.nomad
```
Open Kibana:
http://<PUBLIC_IP>:8888

Then check:

Data views in Stack Management → Data Views.

Logs and metrics in Discover using:

heartbeat-*

metricbeat-*

filebeat-*