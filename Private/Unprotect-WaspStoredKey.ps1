function Unprotect-WaspStoredKey {
    [CmdletBinding()]
    [OutputType([System.Security.SecureString])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]$Protected
    )

    try {
        $secure = ConvertTo-SecureString -String $Protected.Trim() -ErrorAction Stop
        return ConvertTo-WaspSecureKey -ApiKey $secure
    }
    catch {
        # The original message can quote the stored blob.
        throw 'The saved API key could not be decrypted. It can only be read by the Windows user and computer that saved it. Save it again with Set-WaspConfig -ApiKey.'
    }
}
