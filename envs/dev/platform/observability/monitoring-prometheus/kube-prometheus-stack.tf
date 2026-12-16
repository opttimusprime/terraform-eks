resource "helm_release" "monitoring" {
  name      = "monitoring"
  namespace = kubernetes_namespace.monitoring.metadata[0].name

  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  version    = "96.3.0"

  create_namespace = false
  wait             = true
  timeout          = 900

  values = [
    yamlencode({

      prometheus = {
        prometheusSpec = {
          retention = "7d"

          resources = {
            requests = {
              cpu    = "250m"
              memory = "512Mi"
            }
          }

          storageSpec = {
            volumeClaimTemplate = {
              spec = {
                storageClassName = "gp3"
                accessModes      = ["ReadWriteOnce"]

                resources = {
                  requests = {
                    storage = "10Gi"
                  }
                }
              }
            }
          }
        }
      }

      grafana = {
        enabled = true

        resources = {
          requests = {
            cpu    = "100m"
            memory = "256Mi"
          }
        }

        persistence = {
          enabled          = true
          type             = "pvc"
          storageClassName = "gp3"
          accessModes      = ["ReadWriteOnce"]
          size             = "10Gi"
        }

        service = {
          type = "ClusterIP"
        }
      }

      alertmanager = {
        alertmanagerSpec = {

          resources = {
            requests = {
              cpu    = "50m"
              memory = "128Mi"
            }
          }

          storage = {
            volumeClaimTemplate = {
              spec = {
                storageClassName = "gp3"
                accessModes      = ["ReadWriteOnce"]

                resources = {
                  requests = {
                    storage = "5Gi"
                  }
                }
              }
            }
          }
        }
      }

      prometheusOperator = {
        resources = {
          requests = {
            cpu    = "100m"
            memory = "128Mi"
          }
        }
      }

      "kube-state-metrics" = {
        resources = {
          requests = {
            cpu    = "50m"
            memory = "128Mi"
          }
        }
      }

      "prometheus-node-exporter" = {
        resources = {
          requests = {
            cpu    = "50m"
            memory = "64Mi"
          }
        }
      }
    })
  ]

  set_sensitive {
    name  = "grafana.adminPassword"
    value = var.grafana_admin_password
  }

  depends_on = [
    kubernetes_namespace.monitoring
  ]
}
