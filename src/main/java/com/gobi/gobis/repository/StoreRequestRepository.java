package com.gobi.gobis.repository;

import com.gobi.gobis.model.StoreRequest;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface StoreRequestRepository extends JpaRepository<StoreRequest, Long> {
}
