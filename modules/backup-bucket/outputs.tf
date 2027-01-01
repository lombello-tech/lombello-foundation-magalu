output "name" {
  description = "Name of the bucket."
  value       = mgc_object_storage_buckets.this.bucket
}

output "region" {
  description = "Region where the bucket lives."
  value       = mgc_object_storage_buckets.this.region
}
