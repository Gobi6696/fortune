package com.gobi.gobis.repository;

import com.gobi.gobis.model.GRN;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface GRNRepository extends JpaRepository<GRN, Long> {
}
