variable "machine_learning_inference_clusters" {
  description = <<EOT
Map of machine_learning_inference_clusters, attributes below
Required:
    - kubernetes_cluster_id
    - location
    - machine_learning_workspace_id
    - name
Optional:
    - cluster_purpose
    - description
    - tags
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - ssl (block):
        - cert (optional)
        - cname (optional)
        - key (optional)
        - leaf_domain_label (optional)
        - overwrite_existing_domain (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
EOT

  type = map(object({
    kubernetes_cluster_id         = string
    location                      = string
    machine_learning_workspace_id = string
    name                          = string
    cluster_purpose               = optional(string)
    description                   = optional(string)
    tags                          = optional(map(string))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    ssl = optional(object({
      cert                      = optional(string)
      cname                     = optional(string)
      key                       = optional(string)
      leaf_domain_label         = optional(string)
      overwrite_existing_domain = optional(bool)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_inference_clusters : (
        can(regex("^(/[^/]+/[^/]+)+$", v.kubernetes_cluster_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_inference_clusters : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_inference_clusters : (
        v.cluster_purpose == null || (contains(["DenseProd", "DevTest", "FastProd"], v.cluster_purpose))
      )
    ])
    error_message = "must be one of: \"DenseProd\", \"DevTest\", \"FastProd\""
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_inference_clusters : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_inference_clusters : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_inference_clusters : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

