class Signal {
  [string] $Name
  [PSObject] $Sender
  hidden [System.Guid] $Id = [System.Guid]::NewGuid()

  Signal () {
      $this.Sender = $this.Id.Guid
  }

  Signal ([string] $Name) {
      $this.Sender = "Plinker.${Name}"
  }

  connect([ScriptBlock] $Receiver) {
    $this.connect_via($Receiver, $this.Sender)
  }

  connect_via([ScriptBlock] $Receiver, [PSObject] $Sender) {
    $params = @{
        SourceIdentifier = $Sender
        Action = $Receiver
    }

    Register-EngineEvent @params
  }

  send() {
      $this.send($this, $null, $null)
  }

  send([PSObject[]] $EventArguments) {
      $this.send($EventArguments, $null)
  }

  send([PSObject[]] $EventArguments, [PSObject] $MessageData) {
      $this.send($this, $EventArguments, $MessageData)
  }

  send([PSObject] $Sender) {
      $this.send($Sender, $null, $null)
  }

  send([PSObject] $Sender, [PSObject[]] $EventArguments) {
      $this.send($Sender, $EventArguments, $null)
  }

  send([PSObject] $Sender, [PSObject[]] $EventArguments, [PSObject] $MessageData) {
    $params = @{
        SourceIdentifier = $Sender
        Sender = $Sender
    }

    if ($null -ne $EventArguments) {
        $params['EventArguments'] = $EventArguments
    }

    if ($null -ne $MessageData) {
        $params['MessageData'] = $MessageData
    }

    New-Event @params
  }
}
