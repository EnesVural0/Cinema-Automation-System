using Microsoft.AspNetCore.Builder;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using ErzurumSinemaOtomasyon.Data;
using System.Globalization;


var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllersWithViews();

// Session
builder.Services.AddSession(options =>
{
    options.IdleTimeout = TimeSpan.FromMinutes(60);
    options.Cookie.HttpOnly = true;
    options.Cookie.IsEssential = true;
});

// 🔹 BURASI ÖNEMLİ – AddScoped'lar TAM OLARAK BURAYA
builder.Services.AddScoped<DbHelper>();
builder.Services.AddScoped<AuthRepository>();
builder.Services.AddScoped<MovieSessionRepository>();
builder.Services.AddScoped<SeatRepository>();
builder.Services.AddScoped<TicketRepository>();
builder.Services.AddScoped<OwnerHallRepository>();
builder.Services.AddScoped<OwnerSessionRepository>();
builder.Services.AddScoped<AdminMovieRepository>();
builder.Services.AddScoped<BuffetRepository>();
builder.Services.AddDistributedMemoryCache();
builder.Services.AddSession();


var cultureInfo = new CultureInfo("tr-TR");
cultureInfo.NumberFormat.NumberDecimalSeparator = ".";
cultureInfo.NumberFormat.CurrencyDecimalSeparator = ".";

CultureInfo.DefaultThreadCurrentCulture = cultureInfo;
CultureInfo.DefaultThreadCurrentUICulture = cultureInfo;

var app = builder.Build();

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();

app.UseRouting();

app.UseSession();
app.UseAuthentication();
app.UseAuthorization();

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");

app.Run();
