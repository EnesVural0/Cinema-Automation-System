using System.ComponentModel.DataAnnotations;

namespace ErzurumSinemaOtomasyon.Models.Auth
{
    public class LoginVm
    {
        [Required(ErrorMessage = "Email zorunludur.")]
        [EmailAddress(ErrorMessage = "Geçerli bir email giriniz.")]
        public string Email { get; set; } = "";

        [Required(ErrorMessage = "Şifre zorunludur.")]
        public string Password { get; set; } = "";
    }
}
