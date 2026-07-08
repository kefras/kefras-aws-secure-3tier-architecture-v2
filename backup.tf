# 1. KMS Key for Backup Vault Encryption
resource "aws_kms_key" "backup_key" {
  description             = "KMS key for AWS Backup Vault"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = {
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

# 2. AWS Backup Vault
resource "aws_backup_vault" "rds_dev_backup_vault" {
  name        = "rds-dev-backup-vault"
  kms_key_arn = aws_kms_key.backup_key.arn

  tags = {
    Environment = "dev"
  }
}

# 3. AWS Backup Plan with Two Rules
resource "aws_backup_plan" "rds_backup_plan" {
  name = "rds-dev-backup-plan"

  # Rule 1: Daily backups retained for 14 days
  rule {
    rule_name         = "daily_14_day_retention"
    target_vault_name = aws_backup_vault.rds_dev_backup_vault.name
    schedule          = "cron(0 1 * * ? *)" 

    lifecycle {
      delete_after = 14
    }
  }

  # Rule 2: Weekly backups retained for 3 months (90 days)
  rule {
    rule_name         = "weekly_3_month_retention"
    target_vault_name = aws_backup_vault.rds_dev_backup_vault.name
    schedule          = "cron(0 2 ? * 1 *)" 

    lifecycle {
      delete_after = 90
    }
  }

  tags = {
    Environment = "dev"
  }
}

# 4. IAM Role for AWS Backup Service
resource "aws_iam_role" "backup_role" {
  name = "aws-backup-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "backup.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "backup_policy" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
  role       = aws_iam_role.backup_role.name
}

# 5. AWS Backup Selection targeting Tag: Environment=dev
resource "aws_backup_selection" "rds_selection" {
  iam_role_arn = aws_iam_role.backup_role.arn
  name         = "rds-dev-backup-selection"
  plan_id      = aws_backup_plan.rds_backup_plan.id

  selection_tag {
    type  = "STRINGEQUALS"
    key   = "Environment"
    value = "dev"
  }
}