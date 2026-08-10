class API{
  //static const hostConnect = "https://192.168.200.57/your_doctors_api"; //Xamp Server
  static const hostConnect = "https://yourdrs-api.davevasu.com";//Cpanel Server {Provided domain name instead of ip address}
  static const hostConnectUser = "$hostConnect/user";

  //Signup User
  static const validateEmail = "$hostConnect/user/validate_email.php";
  static const signUp = "$hostConnect/user/signup.php";
  static const login = "$hostConnect/user/login.php";
  static const patientAppointment = "$hostConnect/patients/patient_apt_create.php";
  static const appointmentsApi = "$hostConnect/appointments/appointments_api.php";
}