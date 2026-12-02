#!/usr/bin/env bash
# userinfo.sh <namespace>: publishes the demo's URLs and logins on the catalog order page
cd "$(dirname "$0")/.." && . lib/env.sh
ns=${1:?namespace}
host() { oc get route "$1" -n "$2" -o jsonpath='{.spec.host}' 2>/dev/null || true; }
approver=$(oc get secret gitea-approver -n cve-demo-ci -o jsonpath='{.data.password}' | base64 -d)
tpa=$(oc get route -n "$TPA_NS" -o jsonpath='{.items[0].spec.host}' 2>/dev/null || true)
oc create configmap self-healing-access -n "$ns" --dry-run=client -o yaml \
  --from-literal=status="Ready: run demo/cve-fire-drill/run.sh, or start base-watch from the console" \
  --from-literal=app_stage_url="https://$(host app cve-demo-stage)" \
  --from-literal=app_prod_url="https://$(host app cve-demo-prod)" \
  --from-literal=gitea_url="$GITEA_URL/$GITEA_ORG" \
  --from-literal=gitea_approver_user=approver \
  --from-literal=gitea_approver_password="$approver" \
  --from-literal=acs_url="$ACS_URL" \
  --from-literal=acs_admin_password="$ACS_PASS" \
  --from-literal=quay_url="https://$QUAY_HOST" \
  --from-literal=tpa_url="https://$tpa" \
  | oc label --local -f - demo.redhat.com/userinfo= demo.redhat.com/application=self-healing-images -o yaml \
  | oc apply -f - >/dev/null
ok "access details published in configmap $ns/self-healing-access"
