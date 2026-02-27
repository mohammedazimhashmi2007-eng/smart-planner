export function generateCredentials() {
    const userId = `GOV-IND-${Math.floor(100000 + Math.random() * 900000)}`;

    const charset = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*";
    let password = "";
    for (let i = 0; i < 12; i++) {
        password += charset.charAt(Math.floor(Math.random() * charset.length));
    }

    return { userId, password };
}
