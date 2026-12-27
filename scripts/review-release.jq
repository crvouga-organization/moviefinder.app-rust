# Inspect the saved plan in memory. Never log resource values or user inputs.
def allowed:
  (.address | type == "string" and length > 0) and
  .previous_address == null and .change.importing == null and
  (.change.actions as $actions |
    if .mode == "managed" then
      $actions == ["no-op"] or $actions == ["create"] or $actions == ["update"]
    elif .mode == "data" then
      $actions == ["read"] or $actions == ["no-op"]
    else false end);

.format_version == "1.2" and .errored == false and
(.resource_changes | type == "array" and length > 0) and
any(.resource_changes[]; .mode == "managed") and
all(.resource_changes[]; allowed) and
all(.resource_drift[]?; allowed) and
all(.checks[]?; .status == "pass" or .status == "unknown") and
# Key rotation can roll the existing image and settings forward.
([.resource_changes[] | select(.mode == "managed") | .address] | sort) == ([
  "module.service[\"moviefinder-app-rust\"].cloudflare_dns_record.traffic",
  "module.service[\"moviefinder-app-rust\"].cloudflare_dns_record.verification",
  "module.service[\"moviefinder-app-rust\"].graphql_mutation.image",
  "module.service[\"moviefinder-app-rust\"].graphql_mutation.regions",
  "module.service[\"moviefinder-app-rust\"].graphql_mutation.settings",
  "module.service[\"moviefinder-app-rust\"].railway_custom_domain.this",
  "module.service[\"moviefinder-app-rust\"].railway_service.this",
  "module.service[\"moviefinder-app-rust\"].railway_variable_collection.this",
  "planetscale_postgres_branch.this[0]",
  "planetscale_postgres_branch_role.app[0]",
  "railway_project.this"
] | sort) and
all(.resource_changes[] | select(.mode == "managed");
    .change.actions == ["no-op"] or
    (.change.actions == ["update"] and
     (.address as $address | [
  "module.service[\"moviefinder-app-rust\"].graphql_mutation.image",
  "module.service[\"moviefinder-app-rust\"].graphql_mutation.settings"
] | index($address) != null)))
