resource "yandex_compute_snapshot_schedule" "diploma_backup" {
  name        = "diploma-daily-backup"
  description = "Daily backups of all diploma project disks"

  schedule_policy {
    expression = "0 2 * * *"
  }

  snapshot_count = 7

  snapshot_spec {
    description = "Automatic daily backup of diploma infrastructure"

    labels = {
      project = "diploma"
      type    = "automatic"
    }
  }

  labels = {
    project = "diploma"
  }

  disk_ids = [
    "bg0clnj5ovitccji491l",
    "bg0laujtpokcienb3h57",
    "bg0rd9vmmtg3kqt23n2o",
    "fhma61fd64dkch08bbi4",
    "fhmmd86lin0kak5kqprj",
    "fv469bpmukjjj4ojdaru",
    "fv4cqk0kr6h9r2edkuvs"
  ]
}
