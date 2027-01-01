mock_provider "mgc" {}

variables {
  name = "example-backups"
}

run "versions_and_lock_are_on" {
  assert {
    condition     = mgc_object_storage_buckets.this.versioning && mgc_object_storage_buckets.this.lock
    error_message = "A backup that can be overwritten or deleted at once is not a backup."
  }
}

run "rejects_an_invalid_name" {
  command = plan
  variables {
    name = "Example_Backups"
  }
  expect_failures = [var.name]
}
