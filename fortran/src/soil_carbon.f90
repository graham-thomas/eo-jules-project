
program soil_carbon

    use iso_fortran_env, only: real64
    implicit none

    ! Declare variables
    real(real64) :: carbon
    real(real64) :: carbon_input
    real(real64) :: decomposition_rate
    real(real64) :: carbon_loss
    real(real64) :: net_carbon_change

    ! Assign initial values
    carbon = 5000.0_real64
    carbon_input = 500.0_real64
    decomposition_rate = 0.1_real64

    ! Calculate carbon fluxes
    carbon_loss = decomposition_rate * carbon
    net_carbon_change = carbon_input - carbon_loss

    ! Report results
    print *, "Soil carbon stock:", carbon
    print *, "Annual carbon input:", carbon_input
    print *, "Annual carbon loss:", carbon_loss
    print *, "Annual net carbon change:", net_carbon_change

end program soil_carbon
