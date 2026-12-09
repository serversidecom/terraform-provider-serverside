terraform {
  required_providers {
    serverside = {
      source = "serversidecom/serverside"
    }
  }
}

# The key comes from SERVERSIDE_API_KEY when api_key is not set.
provider "serverside" {}
