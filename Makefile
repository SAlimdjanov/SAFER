.DEFAULT_GOAL := all

FC = gfortran
FFLAGS ?= -O2 -std=f2008 -Wall -Wextra # -fno-backtrace
CMAKE ?= cmake

BUILD_DIR := build
OBJ_DIR := $(BUILD_DIR)/obj
MOD_DIR := $(BUILD_DIR)/mod
TH_DIR := $(OBJ_DIR)/modules/thermal_hydraulics

COOLPROP_SRC ?= external/CoolProp
COOLPROP_BUILD := $(BUILD_DIR)/coolprop
COOLPROP_JOBS ?= 2

UTIL_SOURCES := $(wildcard src/utils/*.f90)
UTIL_OBJECTS := $(sort $(OBJ_DIR)/utils/safer_utils.o \
                       $(patsubst src/%.f90,$(OBJ_DIR)/%.o,$(UTIL_SOURCES)))

OBJECTS := $(OBJ_DIR)/core/core_types.o \
           $(OBJ_DIR)/core/core_math.o \
           $(TH_DIR)/th_types.o \
           $(TH_DIR)/th_closures.o \
           $(TH_DIR)/th_initialize.o \
           $(TH_DIR)/th_driver.o \
           $(TH_DIR)/th_solvers.o \
           $(TH_DIR)/th_calculations.o \
           $(UTIL_OBJECTS) \
           $(OBJ_DIR)/io/generate_outputs.o \
           $(OBJ_DIR)/io/read_inputs.o \
           $(OBJ_DIR)/safer.o

TEST_DIR := $(BUILD_DIR)/tests
TEST_U_STAR := $(TEST_DIR)/test_u_star
TEST_OBJECTS := $(OBJ_DIR)/core/core_types.o \
                $(filter $(TH_DIR)/%.o,$(OBJECTS))

.PHONY: tests
tests: $(TEST_U_STAR)
	 ./$(TEST_U_STAR)

$(TEST_U_STAR): tests/test_u_star.f90 $(TEST_OBJECTS) | $(TEST_DIR)
	$(FC) $(FFLAGS) -I"$(MOD_DIR)" $(LDFLAGS) -o "$@" $^ $(LDLIBS)

$(TEST_DIR):
	mkdir -p "$@"

.PHONY: all coolprop clean

all: safer coolprop

safer: $(OBJECTS)
	$(FC) $(LDFLAGS) -o "$@" $(OBJECTS) $(LDLIBS)

$(OBJECTS): $(OBJ_DIR)/%.o: src/%.f90 | $(MOD_DIR)
	mkdir -p "$(@D)"
	$(FC) $(FFLAGS) -J"$(MOD_DIR)" -I"$(MOD_DIR)" -c "$<" -o "$@"

$(MOD_DIR):
	mkdir -p "$@"

$(TH_DIR)/th_types.o: $(OBJ_DIR)/core/core_types.o
$(TH_DIR)/th_calculations.o: $(OBJ_DIR)/core/core_types.o
$(TH_DIR)/th_closures.o: $(TH_DIR)/th_types.o $(TH_DIR)/th_calculations.o
$(TH_DIR)/th_initialize.o: $(TH_DIR)/th_types.o $(TH_DIR)/th_closures.o
$(TH_DIR)/th_solvers.o: $(TH_DIR)/th_closures.o $(TH_DIR)/th_initialize.o \
                        $(OBJ_DIR)/core/core_types.o
$(OBJ_DIR)/utils/safer_utils.o: $(OBJ_DIR)/core/core_types.o
$(OBJ_DIR)/io/generate_outputs.o: $(TH_DIR)/th_types.o $(TH_DIR)/th_calculations.o \
                                  $(OBJ_DIR)/utils/safer_utils.o
$(OBJ_DIR)/io/read_inputs.o: $(TH_DIR)/th_types.o $(TH_DIR)/th_calculations.o \
                             $(OBJ_DIR)/utils/safer_utils.o
$(TH_DIR)/th_driver.o: $(TH_DIR)/th_solvers.o
$(OBJ_DIR)/safer.o: $(TH_DIR)/th_driver.o \
                    $(OBJ_DIR)/utils/safer_utils.o $(OBJ_DIR)/io/generate_outputs.o \
                    $(OBJ_DIR)/io/read_inputs.o

coolprop:
	@test -f "$(COOLPROP_SRC)/CMakeLists.txt" || { \
		echo "CoolProp source missing"; \
		exit 1; \
	}
	$(CMAKE) -S "$(COOLPROP_SRC)" -B "$(COOLPROP_BUILD)" \
		-DCMAKE_BUILD_TYPE=Release -DCOOLPROP_SHARED_LIBRARY=ON
	$(CMAKE) --build "$(COOLPROP_BUILD)" --parallel "$(COOLPROP_JOBS)"

clean:
	$(RM) -r "$(BUILD_DIR)" safer