
# ============================================================
# LOCAL VALUES FOR VPC PEERING PROJECT
# ============================================================
# Local values allow you to assign reusable expressions
# or configuration values to named identifiers.
#
# These values can then be referenced elsewhere in Terraform
# using the local.<name> syntax.
#
# In this project, locals store the EC2 user-data scripts
# for the Primary and Secondary instances.


locals {

  # ==========================================================
  # 1. PRIMARY EC2 USER-DATA SCRIPT
  # ==========================================================
  # Defines the startup commands that execute when the
  # Primary EC2 instance is launched.
  #
  # <<-EOF is Terraform's heredoc syntax. It allows a
  # multiline string to be defined without excessive
  # quotation marks or concatenation.
  #
  # The script uses Bash commands to configure the instance.
  #
  # apt-get update -y:
  # Updates the Ubuntu package repository information.
  #
  # apt-get install -y apache2:
  # Installs the Apache web server.
  #
  # systemctl start apache2:
  # Starts the Apache service.
  #
  # systemctl enable apache2:
  # Configures Apache to start automatically when the
  # instance boots.
  #
  # The echo commands create an HTML webpage displaying
  # the Primary VPC identity and the instance's private IP.
  #
  # ${var.primary} is a Terraform interpolation that inserts
  # the configured Primary AWS region into the webpage.
  #
  # hostname -I is executed by the instance's shell and
  # retrieves its IP addresses.

  primary_user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y apache2
    systemctl start apache2
    systemctl enable apache2
    echo "<h1>Primary VPC Instance - ${var.primary}</h1>" > /var/www/html/index.html
    echo "<p>Private IP: $(hostname -I)</p>" >> /var/www/html/index.html
  EOF


  # ==========================================================
  # 2. SECONDARY EC2 USER-DATA SCRIPT
  # ==========================================================
  # Defines the startup commands for the Secondary EC2
  # instance.
  #
  # It performs the same configuration as the Primary
  # instance:
  #
  # - Updates Ubuntu packages.
  # - Installs Apache.
  # - Starts the Apache web server.
  # - Enables Apache to start automatically after reboot.
  # - Creates an HTML page identifying the Secondary VPC.
  #
  # ${var.secondary} inserts the configured Secondary
  # AWS region into the webpage.
  #
  # The private IP is also displayed to help identify
  # the instance during connectivity testing.

  secondary_user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y apache2
    systemctl start apache2
    systemctl enable apache2
    echo "<h1>Secondary VPC Instance - ${var.secondary}</h1>" > /var/www/html/index.html
    echo "<p>Private IP: $(hostname -I)</p>" >> /var/www/html/index.html
  EOF
}
