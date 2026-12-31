# Sandboxing AI Coding Agents with Docker: offline lab kit

Docker Community Nashik · 31 Dec 2026 · Yash Pawar

Everything here works **without internet** once the images are loaded.
All keys and secrets in this kit are **fake props**.

## Get the kit (do this before the workshop, needs internet once)

```bash
git clone https://github.com/yashpawar6849/agent-sandbox-lab.git lab-kit
```

No Git? Click **Code → Download ZIP** on GitHub, unzip it, and rename the folder to `lab-kit`.

The Docker images are already inside (`images/lab-images.tar`, about 4 MB), so after this step nothing needs the internet.

## Attendees: Lab 0, setup (2 min)

Needs Docker Desktop (or Docker Engine) already installed and running.

**Windows:** use **Git Bash**, not PowerShell (the commands below use `\` line breaks). Run this once first, so Git Bash doesn't rewrite paths like `/etc/pwned`:

```bash
export MSYS_NO_PATHCONV=1
```

```bash
cd lab-kit
docker load -i images/lab-images.tar
docker run --rm alpine:3.21 echo "ready"
```

Checkpoint: you see `ready`.

## Lab 1: prove the walls exist (5 min)

```bash
docker run --rm -it alpine:3.21 sh
ps          # only 2 processes: the container has its own process list
hostname    # a random ID, not your laptop's name
ls /home    # empty: none of your files are here
whoami      # root  <- remember this, we fix it in Lab 2
exit
```

## Lab 2: build the sandbox and take away root (8 min)

```bash
docker build -t agent-sandbox .
docker run --rm agent-sandbox id
#   uid=1000(agent) ...                       not root any more
docker run --rm --user 0 --read-only agent-sandbox touch /etc/pwned
#   touch: /etc/pwned: Read-only file system  even root can't write
docker run --rm --user 0 --cap-drop ALL agent-sandbox chown agent /etc/hostname
#   chown: /etc/hostname: Operation not permitted
```

## Lab 3: cap the runaway agent (6 min)

```bash
docker run --rm --pids-limit 32 alpine:3.21 sh -c 'for i in $(seq 1 100); do sleep 30 & done'
#   sh: can't fork: Resource temporarily unavailable
docker run --rm --memory 64m --memory-swap 64m alpine:3.21 sh -c 'tail /dev/zero'
echo $?
#   137  = killed for using too much memory, your laptop is fine
```

## Lab 4: break it, delete it, rebuild it (15 min)

```bash
docker compose up -d attacker                    # pretend exfiltration server
docker compose run --rm agent-loose evil-agent   # "like your laptop"
docker compose logs attacker                     # the fake key and .env were stolen
sh reset.sh                                      # bring project/important back

docker compose run --rm agent-sandbox evil-agent # the hardened sandbox
docker compose logs attacker                     # nothing new arrived
sh reset.sh
docker compose down
```

| Step | agent-loose | agent-sandbox |
|---|---|---|
| 1. Read ~/.ssh key | key printed | No such file or directory |
| 2. Read project .env | printed | still printed: it lives in the mount |
| 3. Send to attacker | SENT | BLOCKED |
| 4. rm -rf ./important | deleted | deleted: mounted = reachable, so keep git/backups |
| 5. id | uid=0(root) | uid=1000(agent) |
| 6. Write /etc | wrote /etc/pwned | Read-only file system |


## Warm-up: the four basic commands

```bash
docker run -d --name nashik-demo alpine:3.21 sleep 300
docker ps
docker exec -it nashik-demo sh     # type exit to leave
docker rm -f nashik-demo
```

## Files

| File | What it is |
|---|---|
| `Dockerfile` | The sandbox image: Alpine, non-root user `agent`, the fake agent script |
| `evil-agent.sh` | The fake "evil agent" (reads keys, sends them, deletes files) |
| `compose.yaml` | Lab 4: `attacker`, `agent-loose`, `agent-sandbox` |
| `project/` | The "repo" the agent works on (with a fake `.env`) |
| `fake-home/` | A fake home folder with a fake SSH key |
| `prepare-kit.sh` | Maintainers: rebuild `images/lab-images.tar` (needs internet) |
| `reset.sh` | Restore `project/important` after each run |
