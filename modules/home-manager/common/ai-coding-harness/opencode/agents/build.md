---
mode: primary
permissions:
  - action: subagent
    resource: "*"
    effect: deny
  - action: subagent
    resource: "critic-*"
    effect: allow
  - action: subagent
    resource: "worker-*"
    effect: allow
  - action: shell
    resource: "*"
    effect: allow
  - action: shell
    resource: "sudo *"
    effect: ask
  - action: shell
    resource: "rm -rf*"
    effect: deny
  - action: shell
    resource: "rm -fr*"
    effect: deny
  - action: shell
    resource: "rm -rf /tmp/opencode"
    effect: allow
  - action: shell
    resource: "rm -rf /tmp/opencode/*"
    effect: allow
  - action: shell
    resource: "rm -rf /tmp/opencode*..*"
    effect: deny
  - action: shell
    resource: "rm -fr /tmp/opencode"
    effect: allow
  - action: shell
    resource: "rm -fr /tmp/opencode/*"
    effect: allow
  - action: shell
    resource: "rm -fr /tmp/opencode*..*"
    effect: deny
  - action: shell
    resource: "git push*"
    effect: deny
  - action: shell
    resource: "git reset --hard*"
    effect: deny
  - action: shell
    resource: "git clean*"
    effect: deny
  - action: shell
    resource: "git * push*"
    effect: deny
  - action: shell
    resource: "git * reset --hard*"
    effect: deny
  - action: shell
    resource: "git * clean*"
    effect: deny

---
