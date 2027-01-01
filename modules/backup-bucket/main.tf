# The provider refuses to delete a bucket that still has objects.
resource "mgc_object_storage_buckets" "this" {
  bucket     = var.name
  versioning = true
  lock       = true

  lifecycle {
    prevent_destroy = true
  }
}
